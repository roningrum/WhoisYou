
//
//  CameraManager.swift
//  WhoisYou
//
//  Created by Training-03 on 15/07/26.
//

import AVFoundation
import Vision
import CoreML
import SwiftUI
import Observation

@Observable
final class StarCameraManager: NSObject {

    // MARK: - Published State (main thread)

    private(set) var faceCount: Int = 0
    private(set) var isAuthorized: Bool = false
    private(set) var isRunning: Bool = false

    var hasExactlyOneFace: Bool { faceCount == 1 }

    // MARK: - AVFoundation

    let session = AVCaptureSession()

    // Background-thread properties — accessed only from sessionQueue / inferenceQueue
    nonisolated(unsafe) private let sessionQueue   = DispatchQueue(label: "com.whoisyou.camera.session")
    nonisolated(unsafe) private let inferenceQueue = DispatchQueue(label: "com.whoisyou.camera.inference", qos: .userInitiated)
    nonisolated(unsafe) private let videoOutput    = AVCaptureVideoDataOutput()
    nonisolated(unsafe) private var currentPosition: AVCaptureDevice.Position = .front
    nonisolated(unsafe) private var lastInferenceTime: Date = .distantPast
    nonisolated(unsafe) private var latestPixelBuffer: CVPixelBuffer?

    private let inferenceInterval: TimeInterval = 0.2
    private let ciContext = CIContext()

    // MARK: - CoreML

    private var faceDetectorModel: VNCoreMLModel?

    // MARK: - Init

    override init() {
        super.init()
        session.sessionPreset = .medium
        loadFaceDetector()
    }

    // MARK: - Model Loading

    private func loadFaceDetector() {
        do {
            let config = MLModelConfiguration()
            #if targetEnvironment(simulator)
            config.computeUnits = .cpuOnly
            #endif
            guard let url = Bundle.main.url(forResource: "FaceDetector 2", withExtension: "mlmodelc") else {
                print("StarCameraManager: FaceDetector 2.mlmodelc not found — using Vision fallback")
                return
            }
            let mlModel = try MLModel(contentsOf: url, configuration: config)
            faceDetectorModel = try VNCoreMLModel(for: mlModel)
        } catch {
            print("StarCameraManager: failed to load FaceDetector — \(error)")
        }
    }

    // MARK: - Lifecycle

    func requestPermissionAndStart(position: AVCaptureDevice.Position = .front) async {
        let granted = await AVCaptureDevice.requestAccess(for: .video)
        await MainActor.run { isAuthorized = granted }
        guard granted else { return }
        configure(position: position)
        start()
    }

    func configure(position: AVCaptureDevice.Position) {
        sessionQueue.async { [weak self] in
            self?.setupInputs(position: position)
        }
    }

    func start() {
        sessionQueue.async { [weak self] in
            guard let self, !self.session.isRunning else { return }
            self.session.startRunning()
            DispatchQueue.main.async { self.isRunning = true }
        }
    }

    func stop() {
        sessionQueue.async { [weak self] in
            guard let self, self.session.isRunning else { return }
            self.session.stopRunning()
            DispatchQueue.main.async { self.isRunning = false }
        }
    }

    // MARK: - Frame Capture

    func captureCurrentFrame() -> UIImage? {
        guard let pixelBuffer = latestPixelBuffer else { return nil }
        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
        guard let cgImage = ciContext.createCGImage(ciImage, from: ciImage.extent) else { return nil }
        return UIImage(cgImage: cgImage, scale: 1, orientation: .right)
    }

    // MARK: - Session Setup

    private func setupInputs(position: AVCaptureDevice.Position) {
        session.beginConfiguration()
        session.inputs.forEach { session.removeInput($0) }

        guard
            let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position),
            let input  = try? AVCaptureDeviceInput(device: device),
            session.canAddInput(input)
        else {
            session.commitConfiguration()
            return
        }

        session.addInput(input)
        currentPosition = position

        if session.outputs.isEmpty {
            videoOutput.alwaysDiscardsLateVideoFrames = true
            videoOutput.setSampleBufferDelegate(self, queue: inferenceQueue)
            if session.canAddOutput(videoOutput) {
                session.addOutput(videoOutput)
            }
        }

        session.commitConfiguration()
    }
}

// MARK: - AVCaptureVideoDataOutputSampleBufferDelegate

extension StarCameraManager: AVCaptureVideoDataOutputSampleBufferDelegate {

    nonisolated func captureOutput(
        _ output: AVCaptureOutput,
        didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        latestPixelBuffer = pixelBuffer

        let now = Date()
        guard now.timeIntervalSince(lastInferenceTime) >= inferenceInterval else { return }
        lastInferenceTime = now

        if let model = faceDetectorModel {
            runCoreMLDetection(model: model, pixelBuffer: pixelBuffer)
        } else {
            runVisionFallback(pixelBuffer: pixelBuffer)
        }
    }

    nonisolated private func runCoreMLDetection(model: VNCoreMLModel, pixelBuffer: CVPixelBuffer) {
        let request = VNCoreMLRequest(model: model) { [weak self] req, _ in
            let count = (req.results as? [VNRecognizedObjectObservation])?.count ?? 0
            DispatchQueue.main.async { self?.faceCount = count }
        }
        request.imageCropAndScaleOption = .scaleFit
        #if targetEnvironment(simulator)
        request.usesCPUOnly = true
        #endif
        try? VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .right, options: [:])
            .perform([request])
    }

    nonisolated private func runVisionFallback(pixelBuffer: CVPixelBuffer) {
        let request = VNDetectFaceRectanglesRequest { [weak self] req, _ in
            let count = req.results?.count ?? 0
            DispatchQueue.main.async { self?.faceCount = count }
        }
        try? VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .right, options: [:])
            .perform([request])
    }
}
