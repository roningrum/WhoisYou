
//
//  MatchFaceResultView.swift
//  WhoisYou
//
//  Created by Training-03 on 15/07/26.
//

import SwiftUI

// MARK: - Model

struct MatchResult {
    let userImage: Image?
    let artistName: String
    let artistImage: Image?
    let matchPercentage: Int
    let artistDescription: String
}

// MARK: - View

struct MatchFaceResultView: View {
    let result: MatchResult

    @Environment(AppRouter.self) private var router
    @State private var scoreProgress: CGFloat = 0
    @State private var isGenerating = false
    @Environment(\.dismiss) private var dismiss

    private let genService = ImageGenerationService()

    var body: some View {
        ZStack {
            Color(red: 0.07, green: 0.07, blue: 0.16)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                topHeader

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        matchCards
                            .padding(.top, 8)
                        scoreSection
                        artistCard
                        actionButtons
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }

            // Loading overlay while generating
            if isGenerating {
                Color.black.opacity(0.65)
                    .ignoresSafeArea()

                VStack(spacing: 20) {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(.white)
                        .scaleEffect(1.6)

                    Text("Generating your mix...")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)

                    Text("Blending your face with **\(result.artistName)**")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                }
                .padding(36)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24))
            }
        }
        .navigationBarHidden(true)
        .preferredColorScheme(.dark)
        .onAppear {
            withAnimation(.easeOut(duration: 1.2).delay(0.3)) {
                scoreProgress = CGFloat(result.matchPercentage) / 100
            }
        }
    }

    // MARK: - Generate

    private func startGeneration() {
        guard !isGenerating else { return }
        isGenerating = true
        Task {
            let faceImage = router.croppedFaceImage ?? router.capturedImage
            if let faceImage,
               let image = try? await genService.generate(userFace: faceImage, artistName: result.artistName) {
                router.generatedUIImage = image
            }
            isGenerating = false
            router.push(.generateResult)
        }
    }

    // MARK: - Header

    private var topHeader: some View {
        HStack {
            Button { router.popToRoot() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .background(Color.white.opacity(0.1))
                    .clipShape(Circle())
            }

            Spacer()

            Text("Your Match")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)

            Spacer()

            Button {} label: {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 16))
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .background(Color.white.opacity(0.1))
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
    }

    // MARK: - Match Cards

    private var matchCards: some View {
        HStack(spacing: 0) {
            faceCard(image: result.userImage, label: "You", isUser: true)

            // Center score badge
            VStack(spacing: 6) {
                Image(systemName: "bolt.fill")
                    .font(.system(size: 13))
                    .foregroundColor(Color(red: 0.85, green: 0.35, blue: 0.65))
                Text("\(result.matchPercentage)%")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
            }
            .frame(width: 56)

            faceCard(
                image: result.artistImage,
                label: result.artistName.components(separatedBy: " ").first ?? result.artistName,
                isUser: false
            )
        }
    }

    private func faceCard(image: Image?, label: String, isUser: Bool) -> some View {
        ZStack(alignment: .bottomLeading) {
            Group {
                if let image {
                    image
                        .resizable()
                        .scaledToFill()
                } else {
                    Color(red: 0.14, green: 0.12, blue: 0.24)
                        .overlay(
                            Image(systemName: "person.fill")
                                .font(.system(size: 64))
                                .foregroundColor(Color(red: 0.32, green: 0.26, blue: 0.48))
                        )
                }
            }
            .frame(width: 150, height: 196)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(
                        isUser
                            ? AnyShapeStyle(Color.white.opacity(0.14))
                            : AnyShapeStyle(
                                LinearGradient(
                                    colors: [Color(red: 0.85, green: 0.35, blue: 0.65),
                                             Color(red: 0.5, green: 0.25, blue: 0.85)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                              ),
                        lineWidth: 1.8
                    )
            )

            // Label chip
            Text(label)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(
                    isUser
                        ? AnyShapeStyle(Color.black.opacity(0.52))
                        : AnyShapeStyle(
                            LinearGradient(
                                colors: [Color(red: 0.85, green: 0.35, blue: 0.65),
                                         Color(red: 0.5, green: 0.25, blue: 0.85)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                          )
                )
                .clipShape(Capsule())
                .padding(10)
        }
    }

    // MARK: - Score Section

    private var scoreSection: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Match Score")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                Spacer()
                Text("\(result.matchPercentage)% Similar")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Color(red: 0.85, green: 0.35, blue: 0.65))
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 8)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: [Color(red: 0.5, green: 0.25, blue: 0.85),
                                         Color(red: 0.85, green: 0.35, blue: 0.65)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * scoreProgress, height: 8)
                }
            }
            .frame(height: 8)
        }
        .padding(20)
        .background(Color(red: 0.13, green: 0.12, blue: 0.22))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Artist Card

    private var artistCard: some View {
        HStack(spacing: 14) {
            ZStack {
                if let image = result.artistImage {
                    image
                        .resizable()
                        .scaledToFill()
                } else {
                    Color(red: 0.22, green: 0.18, blue: 0.38)
                    Image(systemName: "person.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.white.opacity(0.45))
                }
            }
            .frame(width: 52, height: 52)
            .clipShape(Circle())
            .overlay(
                Circle()
                    .stroke(Color(red: 0.85, green: 0.35, blue: 0.65).opacity(0.55), lineWidth: 1.5)
            )

            VStack(alignment: .leading, spacing: 4) {
                Text(result.artistName)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                Text(result.artistDescription)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.52))
            }

            Spacer()

            Image(systemName: "star.fill")
                .font(.system(size: 14))
                .foregroundColor(Color(red: 0.85, green: 0.35, blue: 0.65))
        }
        .padding(16)
        .background(Color(red: 0.13, green: 0.12, blue: 0.22))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button {
                startGeneration()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "wand.and.stars")
                        .font(.system(size: 16))
                    Text("Generate Mix")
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
            .disabled(isGenerating)

            Button {
                router.popToRoot()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "camera.rotate")
                        .font(.system(size: 15))
                    Text("Retake Photo")
                        .font(.system(size: 15, weight: .medium))
                }
                .foregroundColor(.white.opacity(0.72))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(Color.white.opacity(0.08))
                .clipShape(Capsule())
            }
        }
    }
}

// MARK: - Preview

#Preview {
    MatchFaceResultView(
        result: MatchResult(
            userImage: nil,
            artistName: "Timothée Chalamet",
            artistImage: nil,
            matchPercentage: 72,
            artistDescription: "Actor · French-American"
        )
    )
    .environment(AppRouter())
}
