
//
//  CameraPreviewView.swift
//  WhoisYou
//
//  Created by Training-03 on 15/07/26.
//

import AVFoundation
import SwiftUI

struct CameraPreviewView: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> CameraUIView {
        CameraUIView(session: session)
    }

    func updateUIView(_ uiView: CameraUIView, context: Context) {}

    // UIView subclass that uses AVCaptureVideoPreviewLayer as its backing layer
    final class CameraUIView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }

        var previewLayer: AVCaptureVideoPreviewLayer {
            layer as! AVCaptureVideoPreviewLayer
        }

        init(session: AVCaptureSession) {
            super.init(frame: .zero)
            previewLayer.session = session
            previewLayer.videoGravity = .resizeAspectFill
        }

        required init?(coder: NSCoder) { fatalError() }
    }
}
