
//
//  FaceMLService.swift
//  WhoisYou
//
//  Pipeline: UIImage → FaceDetector (crop) → PublicFigs (artist match)
//

import CoreML
import Vision
import UIKit

// MARK: - Result & Error Types

struct ArtistMatch {
    let artistName: String        // "Keanu Reeves" — display name
    let artistIdentifier: String  // "Keanu_Reeves" — matches Assets.xcassets image name
    let matchPercentage: Int      // 0–100
    let croppedFace: UIImage?
}

enum FaceMLError: Error {
    case noFaceDetected
    case modelNotLoaded
    case classificationFailed
}

// MARK: - Service

final class FaceMLService {

    private var faceDetectorModel: VNCoreMLModel?
    private var artistClassifierModel: VNCoreMLModel?

    init() {
        loadModels()
    }

    // MARK: - Public API

    func process(image: UIImage) async throws -> ArtistMatch {
        guard let cgImage = normalizedCGImage(from: image) else {
            throw FaceMLError.noFaceDetected
        }

        // 1. Detect face → get bounding box
        let faceBox = try await detectFace(in: cgImage)

        // 2. Crop face region
        let croppedFace = cropFace(from: cgImage, boundingBox: faceBox)

        // 3. Classify artist on cropped face
        guard let cropCG = croppedFace?.cgImage ?? cgImage as CGImage? else {
            throw FaceMLError.classificationFailed
        }
        let (name, identifier, confidence) = try await classifyArtist(from: cropCG)

        return ArtistMatch(
            artistName: name,
            artistIdentifier: identifier,
            matchPercentage: Int(confidence * 100),
            croppedFace: croppedFace
        )
    }

    // MARK: - Model Loading

    private func loadModels() {
        let config = MLModelConfiguration()
        #if targetEnvironment(simulator)
        config.computeUnits = .cpuOnly
        #endif

        faceDetectorModel    = loadVisionModel(resource: "FaceDetector 2",  config: config)
        artistClassifierModel = loadVisionModel(resource: "PublicFigs 5",   config: config)
    }

    private func loadVisionModel(resource: String, config: MLModelConfiguration) -> VNCoreMLModel? {
        guard let url = Bundle.main.url(forResource: resource, withExtension: "mlmodelc") else {
            print("FaceMLService: \(resource).mlmodelc not found in bundle")
            return nil
        }
        do {
            let mlModel = try MLModel(contentsOf: url, configuration: config)
            return try VNCoreMLModel(for: mlModel)
        } catch {
            print("FaceMLService: failed to load \(resource) — \(error)")
            return nil
        }
    }

    // MARK: - Face Detection

    private func detectFace(in cgImage: CGImage) async throws -> CGRect {
        // Use FaceDetector model if loaded; fall back to Vision built-in
        if let model = faceDetectorModel {
            return try await detectWithCoreML(model: model, cgImage: cgImage)
        } else {
            return try await detectWithVision(cgImage: cgImage)
        }
    }

    private func detectWithCoreML(model: VNCoreMLModel, cgImage: CGImage) async throws -> CGRect {
        try await withCheckedThrowingContinuation { continuation in
            let request = VNCoreMLRequest(model: model) { req, error in
                if let error { continuation.resume(throwing: error); return }
                guard
                    let observations = req.results as? [VNRecognizedObjectObservation],
                    let best = observations.max(by: { $0.confidence < $1.confidence })
                else {
                    continuation.resume(throwing: FaceMLError.noFaceDetected)
                    return
                }
                continuation.resume(returning: best.boundingBox)
            }
            request.imageCropAndScaleOption = .scaleFit
            #if targetEnvironment(simulator)
            request.usesCPUOnly = true
            #endif
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            do    { try handler.perform([request]) }
            catch { continuation.resume(throwing: error) }
        }
    }

    private func detectWithVision(cgImage: CGImage) async throws -> CGRect {
        try await withCheckedThrowingContinuation { continuation in
            let request = VNDetectFaceRectanglesRequest { req, error in
                if let error { continuation.resume(throwing: error); return }
                guard let face = (req.results as? [VNFaceObservation])?.first else {
                    continuation.resume(throwing: FaceMLError.noFaceDetected)
                    return
                }
                continuation.resume(returning: face.boundingBox)
            }
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            do    { try handler.perform([request]) }
            catch { continuation.resume(throwing: error) }
        }
    }

    // MARK: - Artist Classification

    private func classifyArtist(from cgImage: CGImage) async throws -> (name: String, identifier: String, confidence: Float) {
        guard let model = artistClassifierModel else {
            throw FaceMLError.modelNotLoaded
        }
        return try await withCheckedThrowingContinuation { continuation in
            let request = VNCoreMLRequest(model: model) { req, error in
                if let error { continuation.resume(throwing: error); return }
                guard
                    let results = req.results as? [VNClassificationObservation],
                    let top = results.first
                else {
                    continuation.resume(throwing: FaceMLError.classificationFailed)
                    return
                }
                let identifier = top.identifier  // "Keanu_Reeves"
                let name = identifier.replacingOccurrences(of: "_", with: " ")  // "Keanu Reeves"
                continuation.resume(returning: (name: name, identifier: identifier, confidence: top.confidence))
            }
            request.imageCropAndScaleOption = .centerCrop
            #if targetEnvironment(simulator)
            request.usesCPUOnly = true
            #endif
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            do    { try handler.perform([request]) }
            catch { continuation.resume(throwing: error) }
        }
    }

    // MARK: - Image Helpers

    /// Normalize UIImage orientation so CGImage crops correctly.
    private func normalizedCGImage(from image: UIImage) -> CGImage? {
        UIGraphicsBeginImageContextWithOptions(image.size, false, 1.0)
        image.draw(in: CGRect(origin: .zero, size: image.size))
        let normalized = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return normalized?.cgImage
    }

    /// Convert Vision bounding box (origin bottom-left, normalized) → cropped UIImage.
    private func cropFace(from cgImage: CGImage, boundingBox: CGRect) -> UIImage? {
        let w = CGFloat(cgImage.width)
        let h = CGFloat(cgImage.height)

        // Add 20% padding around the face for better classification context
        let padding: CGFloat = 0.10
        let expandedBox = CGRect(
            x: max(0, boundingBox.origin.x - padding),
            y: max(0, boundingBox.origin.y - padding),
            width: min(1, boundingBox.width  + padding * 2),
            height: min(1, boundingBox.height + padding * 2)
        )

        // Vision: origin bottom-left → flip Y for CGImage (origin top-left)
        let cropRect = CGRect(
            x: expandedBox.origin.x * w,
            y: (1 - expandedBox.origin.y - expandedBox.height) * h,
            width: expandedBox.width  * w,
            height: expandedBox.height * h
        )

        guard let cropped = cgImage.cropping(to: cropRect) else { return nil }
        return UIImage(cgImage: cropped)
    }
}
