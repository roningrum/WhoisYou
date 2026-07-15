
//
//  HomeView.swift
//  WhoisYou
//
//  Created by Training-03 on 15/07/26.
//

import SwiftUI
import AVFoundation

struct HomeView: View {
    @Environment(AppRouter.self) private var router
    @State private var camera = StarCameraManager()
    @State private var selectedTab: TabItem = .scan
    @State private var showFeedback = false

    enum TabItem: String, CaseIterable {
        case home = "HOME"
        case history = "HISTORY"
        case scan = "SCAN"
        case feedback = "FEEDBACK"
        case profile = "PROFILE"

        var icon: String {
            switch self {
            case .home:     return "house.fill"
            case .history:  return "clock.fill"
            case .scan:     return "camera.fill"
            case .feedback: return "bubble.left.fill"
            case .profile:  return "person.fill"
            }
        }
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                topNav
                cameraViewfinder
                instructionText
                    .padding(.vertical, 20)
                tabBar
            }
        }
        .preferredColorScheme(.dark)
        .task {
            await camera.requestPermissionAndStart(position: .front)
        }
        .onDisappear {
            camera.stop()
        }
        .sheet(isPresented: $showFeedback) {
            FeedbackView()
        }
    }

    // MARK: - Top Navigation

    private var topNav: some View {
        HStack {
            Button { exit(0) } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
            }

            Spacer()

            VStack(spacing: 2) {
                Text("AUTO MATCH")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.white)
                    .tracking(2.5)
                Text("Raiyu Scan")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
            }

            Spacer()

            Button {} label: {
                Image(systemName: "camera.filters")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
    }

    // MARK: - Camera Viewfinder

    private var cameraViewfinder: some View {
        GeometryReader { geo in
            ZStack {
                if camera.isAuthorized {
                    CameraPreviewView(session: camera.session)
                } else {
                    Color(white: 0.12)
                }

                // Oval guide — color reflects face detection state
                Ellipse()
                    .stroke(ovalStrokeColor, lineWidth: 2)
                    .frame(
                        width: geo.size.width * 0.62,
                        height: geo.size.height * 0.72
                    )
                    .animation(.easeInOut(duration: 0.25), value: camera.faceCount)
            }
        }
    }

    private var ovalStrokeColor: Color {
        guard camera.isAuthorized else { return Color.white.opacity(0.55) }
        switch camera.faceCount {
        case 1:  return Color(red: 0.2, green: 0.85, blue: 0.5)    // green — exactly 1 face
        case 0:  return Color.white.opacity(0.55)                   // white  — no face
        default: return Color(red: 0.95, green: 0.55, blue: 0.1)   // orange — multiple faces
        }
    }

    // MARK: - Instruction Text

    private var instructionText: some View {
        VStack(spacing: 6) {
            Text(headlineText)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(headlineColor)
                .animation(.easeInOut(duration: 0.2), value: camera.faceCount)

            Text(subtitleText)
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.65))
                .multilineTextAlignment(.center)
                .lineSpacing(3)
        }
        .padding(.horizontal, 28)
    }

    private var headlineText: String {
        guard camera.isAuthorized else { return "Position your face within the frame" }
        switch camera.faceCount {
        case 1:  return "Face detected! Tap scan to continue"
        case 0:  return "Position your face within the frame"
        default: return "Only 1 face allowed in the frame"
        }
    }

    private var headlineColor: Color {
        switch camera.faceCount {
        case 1:  return Color(red: 0.2, green: 0.85, blue: 0.5)
        default: return .white
        }
    }

    private var subtitleText: String {
        guard camera.isAuthorized else {
            return "Ensure good lighting. We'll handle the cropping automatically for\nthe best match."
        }
        switch camera.faceCount {
        case 1:  return "Hold still — we'll crop your face automatically."
        case 0:  return "Ensure good lighting. We'll handle the cropping automatically for\nthe best match."
        default: return "Please make sure only one person is visible in the frame."
        }
    }

    // MARK: - Tab Bar

    private var tabBar: some View {
        HStack(alignment: .bottom) {
            ForEach(TabItem.allCases, id: \.self) { tab in
                Spacer()
                Button {
                    selectedTab = tab
                    if tab == .scan, camera.hasExactlyOneFace {
                        router.capturedImage = camera.captureCurrentFrame()
                        router.push(.classify)
                    } else if tab == .feedback {
                        showFeedback = true
                    }
                } label: {
                    if tab == .scan {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color(red: 0.85, green: 0.35, blue: 0.65),
                                                 Color(red: 0.65, green: 0.25, blue: 0.75)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 58, height: 58)
                                .shadow(color: Color.purple.opacity(0.5), radius: 10, y: 4)
                                .opacity(camera.hasExactlyOneFace ? 1.0 : 0.35)
                            Image(systemName: tab.icon)
                                .font(.system(size: 24))
                                .foregroundColor(.white)
                        }
                        .offset(y: -14)
                        .animation(.easeInOut(duration: 0.2), value: camera.hasExactlyOneFace)
                    } else {
                        VStack(spacing: 4) {
                            Image(systemName: tab.icon)
                                .font(.system(size: 20))
                            Text(tab.rawValue)
                                .font(.system(size: 9, weight: .medium))
                        }
                        .foregroundColor(selectedTab == tab ? .white : .white.opacity(0.4))
                    }
                }
                Spacer()
            }
        }
        .padding(.top, 10)
        .padding(.bottom, 20)
        .background(Color(white: 0.1))
    }
}

#Preview {
    HomeView()
        .environment(AppRouter())
}
