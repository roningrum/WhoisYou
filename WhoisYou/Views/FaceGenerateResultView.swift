
//
//  FaceGenerateResultView.swift
//  WhoisYou
//

import SwiftUI
import Photos

struct FaceGenerateResultView: View {

    @Environment(AppRouter.self) private var router
    @State private var savedToast = false

    var body: some View {
        ZStack {
            Color(red: 0.07, green: 0.07, blue: 0.16)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                topHeader
                resultScrollView
            }
        }
        .navigationBarHidden(true)
        .preferredColorScheme(.dark)
    }

    // MARK: - Result View

    private var resultScrollView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                titleSection
                    .padding(.top, 4)
                blendedImagePanel
                descriptionText
                actionButtons
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 48)
        }
    }

    // MARK: - Header

    private var topHeader: some View {
        HStack {
            Button { router.popToRoot() } label: {
                Image(systemName: "arrow.left")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
            }

            Spacer()

            Text("Raiyu")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)

            Spacer()

            Color.clear.frame(width: 40, height: 40)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    // MARK: - Title

    private var titleSection: some View {
        Text("The Perfect Blend")
            .font(.system(size: 34, weight: .bold))
            .foregroundStyle(
                LinearGradient(
                    colors: [Color(red: 0.95, green: 0.4, blue: 0.7),
                             Color(red: 0.6, green: 0.28, blue: 0.9)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .multilineTextAlignment(.center)
    }

    // MARK: - Generated Image Panel

    private var blendedImagePanel: some View {
        ZStack(alignment: .topTrailing) {
            Group {
                if let img = router.generatedUIImage {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFill()
                } else {
                    Color(red: 0.14, green: 0.12, blue: 0.24)
                        .overlay(
                            Image(systemName: "wand.and.stars")
                                .font(.system(size: 60))
                                .foregroundColor(Color(red: 0.42, green: 0.32, blue: 0.62))
                        )
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 380)
            .clipShape(RoundedRectangle(cornerRadius: 20))

            Text("~\(router.matchResult.matchPercentage)% Match")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(
                    LinearGradient(
                        colors: [Color(red: 0.85, green: 0.35, blue: 0.65),
                                 Color(red: 0.5, green: 0.25, blue: 0.85)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(Capsule())
                .padding(12)
        }
    }

    // MARK: - Description

    private var descriptionText: some View {
        Text("Your features have been merged with **\(router.matchResult.artistName)** to create this unique Raiyu result.")
            .font(.system(size: 14))
            .foregroundColor(.white.opacity(0.62))
            .multilineTextAlignment(.center)
            .lineSpacing(4)
            .padding(.horizontal, 8)
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {
        VStack(spacing: 12) {
            // Save Image — full width, gradient
            Button { saveImage() } label: {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.down.to.line")
                        .font(.system(size: 15, weight: .semibold))
                    Text("Save Image")
                        .font(.system(size: 16, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    LinearGradient(
                        colors: [Color(red: 0.5, green: 0.25, blue: 0.85),
                                 Color(red: 0.85, green: 0.35, blue: 0.65)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(Capsule())
            }

            // Retake Scan
            Button { router.popToRoot() } label: {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 14))
                    Text("Retake Scan")
                        .font(.system(size: 14, weight: .medium))
                }
                .foregroundColor(.white.opacity(0.72))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.white.opacity(0.08))
                .clipShape(Capsule())
            }
        }
        .overlay(alignment: .top) {
            if savedToast {
                toastBanner
                    .offset(y: -52)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.3), value: savedToast)
    }

    private var toastBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(Color(red: 0.2, green: 0.85, blue: 0.5))
            Text("Saved to Photos")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial, in: Capsule())
    }

    // MARK: - Actions

    private func saveImage() {
        guard let image = router.generatedUIImage else { return }

        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            guard status == .authorized || status == .limited else { return }
            PHPhotoLibrary.shared().performChanges({
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            }) { success, _ in
                guard success else { return }
                DispatchQueue.main.async {
                    savedToast = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                        savedToast = false
                    }
                }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    FaceGenerateResultView()
        .environment(AppRouter())
}
