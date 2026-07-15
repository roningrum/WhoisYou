
//
//  FaceDetectionErrorModal.swift
//  WhoisYou
//
//  Created by Training-03 on 15/07/26.
//

import SwiftUI

// MARK: - Modal View

struct FaceDetectionErrorModal: View {
    @Binding var isPresented: Bool

    var body: some View {
        ZStack {
            // Dimmed blurred backdrop
            Rectangle()
                .fill(.ultraThinMaterial)
                .background(Color.black.opacity(0.55))
                .ignoresSafeArea()

            // Card
            VStack(spacing: 0) {
                // Warning icon
                ZStack {
                    Circle()
                        .fill(Color(red: 0.62, green: 0.07, blue: 0.07))
                        .frame(width: 66, height: 66)

                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundColor(.white)
                }
                .padding(.bottom, 22)

                // Title
                Text("Human Face Not\nDetected")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .padding(.bottom, 14)

                // Description
                Text("Oops! Raiyu only works on humans. Please ensure your face is clearly visible within the frame.")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.58))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.bottom, 30)

                // Got it button
                Button {
                    withAnimation(.easeOut(duration: 0.2)) {
                        isPresented = false
                    }
                } label: {
                    Text("Got it")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color(red: 0.55, green: 0.35, blue: 0.85))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(Color(red: 0.82, green: 0.72, blue: 0.97))
                        .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 32)
            .background(Color(red: 0.17, green: 0.16, blue: 0.26))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .padding(.horizontal, 36)
            .transition(.opacity.combined(with: .scale(scale: 0.95)))
        }
    }
}

// MARK: - View Modifier

struct FaceDetectionErrorModifier: ViewModifier {
    @Binding var isPresented: Bool

    func body(content: Content) -> some View {
        ZStack {
            content
            if isPresented {
                FaceDetectionErrorModal(isPresented: $isPresented)
            }
        }
        .animation(.easeOut(duration: 0.22), value: isPresented)
    }
}

extension View {
    func faceDetectionError(isPresented: Binding<Bool>) -> some View {
        modifier(FaceDetectionErrorModifier(isPresented: isPresented))
    }
}

// MARK: - Preview

#Preview("Error shown") {
    ZStack {
        Color(red: 0.07, green: 0.07, blue: 0.16).ignoresSafeArea()
        FaceDetectionErrorModal(isPresented: .constant(true))
    }
}

#Preview("Triggered from button") {
    FaceDetectionErrorDemo()
}

private struct FaceDetectionErrorDemo: View {
    @State private var showError = false

    var body: some View {
        ZStack {
            Color(red: 0.07, green: 0.07, blue: 0.16).ignoresSafeArea()
            Button("Show Error") { showError = true }
                .foregroundColor(.white)
        }
        .faceDetectionError(isPresented: $showError)
    }
}
