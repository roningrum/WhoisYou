
//
//  ContentView.swift
//  WhoisYou
//
//  Created by Training-03 on 15/07/26.
//

import SwiftUI

struct ContentView: View {
    @State private var router = AppRouter()

    var body: some View {
        NavigationStack(path: $router.path) {
            HomeView()
                .navigationDestination(for: AppRoute.self) { route in
                    switch route {
                    case .classify:
                        ClassifyFaceView()

                    case .matchResult:
                        MatchFaceResultView(result: router.matchResult)

                    case .generateResult:
                        FaceGenerateResultView()
                    }
                }
        }
        .environment(router)
    }
}

#Preview {
    ContentView()
}
