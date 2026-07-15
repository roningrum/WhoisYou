//
//  SplashView.swift
//  WhoisYou
//

import SwiftUI

struct SplashView: View {
    @State private var logoScale: CGFloat  = 0.72
    @State private var logoOpacity: Double = 0
    @State private var textOpacity: Double = 0
    @State private var glowRadius: CGFloat = 0
    @State private var ringScale: CGFloat  = 0.6
    @State private var ringOpacity: Double = 0

    var body: some View {
        ZStack {
            // Background
            Color(red: 0.05, green: 0.05, blue: 0.13)
                .ignoresSafeArea()

            // Soft radial glow behind logo
            RadialGradient(
                colors: [
                    Color(red: 0.45, green: 0.2, blue: 0.75).opacity(0.35),
                    Color.clear
                ],
                center: .center,
                startRadius: 0,
                endRadius: 180
            )
            .ignoresSafeArea()
            .scaleEffect(ringScale)
            .opacity(ringOpacity)

            VStack(spacing: 28) {
                // Logo mark
                logoMark
                    .scaleEffect(logoScale)
                    .opacity(logoOpacity)

                // Wordmark
                VStack(spacing: 6) {
                    Text("Raiyu AI")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(red: 0.65, green: 0.35, blue: 0.95),
                                         Color(red: 0.9,  green: 0.35, blue: 0.75)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )

                    Text("FACE MATCH")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white.opacity(0.45))
                        .tracking(5)
                }
                .opacity(textOpacity)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { animate() }
    }

    // MARK: - Logo Mark

    private var logoMark: some View {
        ZStack {
            // Glow ring
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color(red: 0.65, green: 0.35, blue: 0.95).opacity(0.7),
                                 Color(red: 0.9,  green: 0.35, blue: 0.75).opacity(0.3)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2
                )
                .frame(width: 136, height: 136)
                .blur(radius: glowRadius)

            // App icon
            Image(uiImage: UIImage(named: "AppLogo") ?? UIImage())
                .resizable()
                .scaledToFit()
                .frame(width: 120, height: 120)
                .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        }
        .shadow(color: Color(red: 0.65, green: 0.35, blue: 0.95).opacity(0.55),
                radius: 28, x: 0, y: 8)
    }

    // MARK: - Animation

    private func animate() {
        // Glow ring
        withAnimation(.easeOut(duration: 1.0)) {
            ringScale   = 1.0
            ringOpacity = 1.0
        }

        // Logo entrance
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.2)) {
            logoScale   = 1.0
            logoOpacity = 1.0
        }

        // Glow pulse
        withAnimation(.easeInOut(duration: 0.8).delay(0.4)) {
            glowRadius = 6
        }

        // Text fade in
        withAnimation(.easeOut(duration: 0.6).delay(0.6)) {
            textOpacity = 1.0
        }
    }
}

#Preview {
    SplashView()
}
