//
//  ClassifyFaceView.swift
//  WhoisYou
//
//  Created by Training-03 on 15/07/26.
//

import SwiftUI

struct ClassifyFaceView: View {
    @Environment(AppRouter.self) private var router
    @State private var scanLineY: CGFloat = -113
    @State private var progress: CGFloat = 0.0
    @State private var showFaceError = false
    @State private var hasStarted = false

    private let mlService = FaceMLService()

    var body: some View {
        ZStack {
            Color(red: 0.07, green: 0.07, blue: 0.16)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                topHeader
                Spacer()
                faceScanner
                Spacer().frame(height: 36)
                statusSection
                Spacer().frame(height: 20)
                statsRow
                Spacer()
            }
        }
        .navigationBarHidden(true)
        .faceDetectionError(isPresented: $showFaceError)
        .onAppear {
            guard !hasStarted else { return }
            hasStarted = true

            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                scanLineY = 113
            }
            withAnimation(.easeOut(duration: 3.0)) {
                progress = 1.0
            }

            Task {
                await runMLPipeline()
            }
        }
    }

    // MARK: - ML Pipeline

    private func runMLPipeline() async {
        guard let capturedImage = router.capturedImage else {
            // No captured frame — show error
            showFaceError = true
            return
        }

        do {
            // Run ML and 6-second minimum display time concurrently
            async let mlResult = mlService.process(image: capturedImage)
            async let minDelay: Void = Task.sleep(for: .seconds(6))
            let (match, _) = try await (mlResult, minDelay)

            router.croppedFaceImage = match.croppedFace
            let userFaceImage: Image? = match.croppedFace.map { Image(uiImage: $0) }
            // Asset names always use underscores (e.g. "Hany_Budiarti")
            // Normalize regardless of what the ML identifier returns
            let assetName = match.artistIdentifier.replacingOccurrences(of: " ", with: "_")
            let artistImage: Image? = UIImage(named: assetName).map { Image(uiImage: $0) }

            router.matchResult = MatchResult(
                userImage: userFaceImage,
                artistName: match.artistName,
                artistImage: artistImage,
                matchPercentage: match.matchPercentage,
                artistDescription: ""
            )
            router.push(.matchResult)

        } catch FaceMLError.noFaceDetected {
            showFaceError = true

        } catch {
            print("ClassifyFaceView: ML error — \(error)")
            showFaceError = true
        }
    }

    // MARK: - Top Header

    private var topHeader: some View {
        HStack {
            Text("Raiyu")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)

            Spacer()

            HStack(spacing: 12) {
                Button {
                } label: {
                    Image(systemName: "bell")
                        .font(.system(size: 18))
                        .foregroundColor(.white.opacity(0.75))
                }

                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.4, green: 0.2, blue: 0.7),
                                Color(red: 0.6, green: 0.3, blue: 0.85),
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 34, height: 34)
                    .overlay(
                        Image(systemName: "person.fill")
                            .font(.system(size: 15))
                            .foregroundColor(.white)
                    )
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }

    // MARK: - Face Scanner

    private var faceScanner: some View {
        ZStack {
            // Outer dashed ring
            Circle()
                .stroke(
                    Color(red: 0.5, green: 0.3, blue: 0.8).opacity(0.4),
                    style: StrokeStyle(lineWidth: 1.2, dash: [5, 5])
                )
                .frame(width: 256, height: 256)

            // Face circle — shows captured selfie
            Circle()
                .fill(Color(red: 0.11, green: 0.09, blue: 0.21))
                .frame(width: 226, height: 226)
                .overlay(
                    ZStack {
                        // Captured selfie (or fallback icon)
                        if let captured = router.capturedImage {
                            Image(uiImage: captured)
                                .resizable()
                                .scaledToFill()
                        } else {
                            Image(systemName: "person.fill")
                                .font(.system(size: 95))
                                .foregroundColor(Color(red: 0.28, green: 0.22, blue: 0.42))
                        }

                        // Scan grid overlay
                        scanGrid

                        // Animated scan line
                        LinearGradient(
                            colors: [
                                .clear,
                                Color(red: 0.5, green: 0.8, blue: 1.0).opacity(0.55),
                                .clear,
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: 6)
                        .offset(y: scanLineY)
                    }
                    .clipShape(Circle())
                )
                .overlay(
                    Circle()
                        .stroke(
                            Color(red: 0.5, green: 0.3, blue: 0.8).opacity(0.6),
                            lineWidth: 1.5
                        )
                )

            // Corner bracket guides
            scanBrackets
        }
        .frame(width: 268, height: 268)
    }

    private var scanGrid: some View {
        Canvas { context, size in
            let spacing: CGFloat = 15
            let lineColor = Color.cyan.opacity(0.12)

            var y: CGFloat = 0
            while y <= size.height {
                var path = Path()
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
                context.stroke(path, with: .color(lineColor), lineWidth: 0.6)
                y += spacing
            }

            var x: CGFloat = 0
            while x <= size.width {
                var path = Path()
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height))
                context.stroke(path, with: .color(lineColor), lineWidth: 0.6)
                x += spacing
            }
        }
    }

    private var scanBrackets: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let len: CGFloat = 26
            let lw: CGFloat = 2.5
            let color = Color.white.opacity(0.88)

            Path { p in
                // Top-left
                p.move(to: CGPoint(x: 0, y: len))
                p.addLine(to: CGPoint(x: 0, y: 0))
                p.addLine(to: CGPoint(x: len, y: 0))
                // Top-right
                p.move(to: CGPoint(x: w - len, y: 0))
                p.addLine(to: CGPoint(x: w, y: 0))
                p.addLine(to: CGPoint(x: w, y: len))
                // Bottom-right
                p.move(to: CGPoint(x: w, y: h - len))
                p.addLine(to: CGPoint(x: w, y: h))
                p.addLine(to: CGPoint(x: w - len, y: h))
                // Bottom-left
                p.move(to: CGPoint(x: len, y: h))
                p.addLine(to: CGPoint(x: 0, y: h))
                p.addLine(to: CGPoint(x: 0, y: h - len))
            }
            .stroke(color, lineWidth: lw)
        }
    }

    // MARK: - Status Section

    private var statusSection: some View {
        VStack(spacing: 8) {
            Text("Initializing Core...")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)

            Text("Establishing secure connection to StarNet.")
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.5))

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 3)

                    RoundedRectangle(cornerRadius: 2)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.5, green: 0.25, blue: 0.85),
                                    Color(red: 0.85, green: 0.35, blue: 0.65),
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * progress, height: 3)
                }
            }
            .frame(height: 3)
            .padding(.top, 8)
        }
        .padding(.horizontal, 40)
    }

    // MARK: - Stats Row

    private var statsRow: some View {
        HStack(spacing: 20) {
            statBadge(
                icon: "checkmark.circle.fill",
                text: "BIO-SIGNATURE: OK",
                iconColor: Color(red: 0.2, green: 0.85, blue: 0.5)
            )
            statBadge(
                icon: "cylinder.split.1x2",
                text: "DATA: 10k+ STARS",
                iconColor: .white.opacity(0.65)
            )
        }
    }

    private func statBadge(icon: String, text: String, iconColor: Color)
        -> some View
    {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundColor(iconColor)
            Text(text)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.white.opacity(0.7))
        }
    }
}

#Preview {
    ClassifyFaceView()
        .environment(AppRouter())
}
