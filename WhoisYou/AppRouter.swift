
//
//  AppRouter.swift
//  WhoisYou
//
//  Created by Training-03 on 15/07/26.
//

import SwiftUI
import UIKit
import Observation

enum AppRoute: Hashable {
    case classify
    case matchResult
    case generateResult
}

@Observable
class AppRouter {
    var path: [AppRoute] = []

    /// Raw frame captured by HomeView when the user taps SCAN.
    var capturedImage: UIImage? = nil

    /// Cropped face UIImage produced by FaceMLService — used as input for image generation.
    var croppedFaceImage: UIImage? = nil

    /// Generated image from Bytedance Seedream — passed to FaceGenerateResultView.
    var generatedUIImage: UIImage? = nil

    // Shared state passed between screens
    var matchResult: MatchResult = MatchResult(
        userImage: nil,
        artistName: "",
        artistImage: nil,
        matchPercentage: 0,
        artistDescription: ""
    )
    func push(_ route: AppRoute) {
        path.append(route)
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func popToRoot() {
        path.removeAll()
    }
}
