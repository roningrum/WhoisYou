# Raiyu (WhoisYou) — Claude Code Context

## Working Motto
"Age Quod Agis" - do what you do, code what you code.

## Project Overview
**Raiyu** is an iOS face-matching app. Point your camera at someone, it detects the face, classifies which celebrity they resemble using CoreML, and optionally generates an AI-blended portrait via Bytedance Seedream.

Xcode project: `WhoisYou/WhoisYou.xcodeproj`  
Deployment target: iOS 17+ (uses `@Observable` macro)  
Language: Swift / SwiftUI only — no UIKit view controllers, no Combine

---

## App Flow
```
HomeView (live camera)
  → tap SCAN (gated: exactly 1 face detected)
  → ClassifyFaceView (shows captured selfie + scanning animation, runs ML, 6s min)
  → MatchFaceResultView (user face left, artist face right, % score)
  → tap "Generate Mix" (loading overlay, calls Bytedance Seedream API)
  → FaceGenerateResultView (shows generated blended portrait)
```
Back from any result screen → `popToRoot()` → HomeView.

---

## Navigation
`AppRouter` (`@Observable`) owns `path: [AppRoute]`.  
Routes: `.classify`, `.matchResult`, `.generateResult`  
Passed via `.environment(router)` from `ContentView`.

Key router properties:
- `capturedImage: UIImage?` — raw selfie from camera
- `croppedFaceImage: UIImage?` — ML-cropped face, used for generation
- `matchResult: MatchResult` — artist name, images, % score
- `generatedUIImage: UIImage?` — Seedream output, shown in FaceGenerateResultView

---

## Key Files

| File | Role |
|------|------|
| `HomeView.swift` | Live camera, face count gate, SCAN button |
| `CameraManager.swift` | `StarCameraManager` — AVFoundation + live face detection |
| `Views/ClassifyFaceView.swift` | Scanning animation + ML pipeline trigger |
| `Views/MatchFaceResultView.swift` | Comparison cards + "Generate Mix" loading |
| `Views/FaceGenerateResultView.swift` | Displays generated image from router |
| `FaceMLService.swift` | CoreML pipeline: detect face → crop → classify artist |
| `ImageGenerationService.swift` | Bytedance Seedream API call |
| `Constant.swift` | `APIConfig` — base URL, API key, model, prompt template |
| `AppRouter.swift` | Navigation state + shared data between screens |
| `Components/CameraPreviewView.swift` | `UIViewRepresentable` AVCaptureVideoPreviewLayer |
| `Components/FaceDetectionErrorModal.swift` | Error modal for no-face / multi-face |

---

## ML Pipeline (`FaceMLService`)
1. `FaceDetector 2.mlpackage` → object detection → bounding box of face
2. Crop face from bounding box (Vision coords: bottom-left origin → flip Y)
3. `PublicFigs 5.mlpackage` → image classifier → top `VNClassificationObservation`
4. Returns `ArtistMatch(artistName, artistIdentifier, matchPercentage, croppedFace)`
   - `artistIdentifier` = raw ML label e.g. `Keanu_Reeves` (matches asset name)
   - `artistName` = display name e.g. `Keanu Reeves`

Models loaded via `Bundle.main.url(forResource:withExtension: "mlmodelc")`.  
Simulator: `config.computeUnits = .cpuOnly`.

---

## Artist Images
158 celebrity photos live in `Resources/Assets.xcassets/*.imageset`.  
Named exactly as ML identifiers: `Keanu_Reeves`, `Emma_Stone`, etc.  
Load with: `UIImage(named: match.artistIdentifier)`  
Source zip: `Assets/images.zip` (kept for reference).

---

## Bytedance Seedream API
- Base URL: `https://ark.ap-southeast.bytepluses.com/api/v3`
- Endpoint: `POST /images/generations`
- Model: `seedream-4-0-250828`
- API key in `Constant.swift → APIConfig.apiKey`
- Input: user face as `data:image/jpeg;base64,...` in `"image"` field
- Output: `data[0].url` → download → `UIImage`
- Prompt is artist-aware: `APIConfig.generateMixPrompt(artistName:)`

---

## Camera (`StarCameraManager`)
- Named `StarCameraManager` (not `CameraManager`) to avoid LegacyArchive conflict
- `faceCount` updated via `FaceDetector 2` CoreML or `VNDetectFaceRectanglesRequest` fallback
- `hasExactlyOneFace` gates the SCAN button
- `captureCurrentFrame() -> UIImage?` grabs latest `CVPixelBuffer`
- Always front camera (selfie only — full body mode removed)

---

## LegacyArchive
`Resources/LegacyArchive/` contains the old WhatInMyFridge project for reference.  
All conflicting files are wrapped in `#if false` to exclude from compilation:
- `LegacyArchive/WhatInMyFridge/Views/HomeView.swift`
- `LegacyArchive/WhatInMyFridge/Views/CameraPreviewView.swift`
- `LegacyArchive/WhatInMyFridge/Services/CameraManager.swift`

Reference project (full source, not wrapped): `/Users/training-03/Documents/SwiftProgramming/WhatInMyFridge/`

---

## Code Conventions
- `@Observable` + `@Environment` for state (iOS 17+, no `@StateObject`/`@ObservedObject`)
- `async/await` everywhere — no Combine, no completion handlers in new code
- `async let` for parallel work (e.g. ML + minimum display timer in ClassifyFaceView)
- No force-unwrap; `guard let` or optional chaining
- Comments only for non-obvious WHY, not WHAT
