//
//  AboutView.swift
//  WhoisYou
//

import SwiftUI

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss

    private let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    private let buildNumber = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"

    var body: some View {
        ZStack {
            Color(red: 0.07, green: 0.07, blue: 0.16).ignoresSafeArea()

            VStack(spacing: 0) {
                topHeader

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        logoSection
                        infoCards
                        techStack
                        versionBadge
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 48)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Header

    private var topHeader: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 38, height: 38)
                    .background(Color.white.opacity(0.1))
                    .clipShape(Circle())
            }
            Spacer()
            Text("About")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
            Spacer()
            Color.clear.frame(width: 38, height: 38)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
    }

    // MARK: - Logo

    private var logoSection: some View {
        VStack(spacing: 14) {
            Image(uiImage: UIImage(named: "AppLogo") ?? UIImage())
                .resizable()
                .scaledToFit()
                .frame(width: 90, height: 90)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .shadow(color: Color(red: 0.65, green: 0.35, blue: 0.95).opacity(0.45), radius: 16)

            Text("Raiyu AI")
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(red: 0.65, green: 0.35, blue: 0.95),
                                 Color(red: 0.9,  green: 0.35, blue: 0.75)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )

            Text("FACE MATCH")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.white.opacity(0.4))
                .tracking(4)
        }
        .padding(.top, 8)
    }

    // MARK: - Info Cards

    private var infoCards: some View {
        VStack(spacing: 12) {
            infoRow(icon: "sparkles",
                    title: "What is Raiyu?",
                    body: "Raiyu uses on-device AI to match your face with a celebrity look-alike, then optionally generates a blended portrait using Bytedance Seedream.")

            infoRow(icon: "lock.shield.fill",
                    title: "Privacy First",
                    body: "All face detection and classification happens entirely on your device. Your photo is never stored or sent to any server unless you choose to generate a mix.")

            infoRow(icon: "cpu.fill",
                    title: "Powered By",
                    body: "CoreML · Vision · NaturalLanguage · Bytedance Seedream 4.0")
        }
    }

    private func infoRow(icon: String, title: String, body: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(red: 0.65, green: 0.35, blue: 0.95),
                                 Color(red: 0.9,  green: 0.35, blue: 0.75)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                Text(body)
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.55))
                    .lineSpacing(4)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - Tech Stack

    private var techStack: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Built With")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white.opacity(0.5))
                .padding(.leading, 4)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(["SwiftUI", "CoreML", "Vision", "AVFoundation",
                         "NaturalLanguage", "Seedream API"], id: \.self) { tech in
                    Text(tech)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.75))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color.white.opacity(0.06))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
        }
    }

    // MARK: - Version

    private var versionBadge: some View {
        VStack(spacing: 4) {
            Text("Version \(appVersion) (\(buildNumber))")
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.3))

            Text("Made with ♥ for hackathon")
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.2))
        }
        .padding(.top, 4)
    }
}

#Preview {
    AboutView()
}
