//
//  WhoisYouApp.swift
//  WhoisYou
//
//  Created by Training-03 on 15/07/26.
//

import SwiftUI

@main
struct WhoisYouApp: App {
    @State private var showSplash = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                ContentView()
                    .opacity(showSplash ? 0 : 1)

                if showSplash {
                    SplashView()
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.5), value: showSplash)
            .task {
                try? await Task.sleep(for: .seconds(2.5))
                showSplash = false
            }
        }
    }
}
