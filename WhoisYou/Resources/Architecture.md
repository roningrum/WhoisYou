# WhoisYou — App Architecture & Flow

## Overview

WhoisYou lets users take a photo (selfie or back camera), automatically crops the face, matches it to a celebrity look-alike using an on-device ML model, and optionally generates a blended face photo via an AI API that can be downloaded.

---

## App Flow

### Step 1 — Open Camera
- App launches into the camera screen (`HomeView`).
- User chooses capture mode: **Selfie** (front camera) or **Full Body** (back camera).

---

### Step 2 — Capture Photo
- User taps the shutter button to take the photo.
- Both front and back camera are supported depending on the selected mode.

---

### Step 3 — Auto Crop
- The captured photo is automatically cropped to isolate the face region.
- No manual input required from the user.

```
Captured Photo → Auto Crop → Cropped Face Image
```

---

### Step 4 — ML Processing (Background)
- The cropped image is passed to an **on-device ML model** that runs in the background.
- The model does two things:
  1. **Face / No-Face classification** — validates a face is present.
  2. **Artist matching** — finds the most similar celebrity / artist look-alike.

```
Cropped Face → ML Model → { face detected: Bool, matched artist: Artist }
```

> If no face is detected, the user is prompted to retake the photo.

---

### Step 5 — Show Match Result
- App displays the ML result:
  - User's cropped face
  - Matched artist photo + name
  - Similarity score

---

### Step 6 — Generate Blended Photo (Optional)
- If the user wants to see a blend of their face and the matched artist, they tap a "Generate Mix" button.
- App calls an **AI image generation API** with both images as input.
- The API returns a newly generated blended photo.

```
User Face + Artist Photo → AI Image API → Generated Blend Photo
```

---

### Step 7 — Show & Download Result
- The generated blend photo is displayed to the user.
- User can **download** the photo to their device (saved to Photo Library).

---

## Full Data Flow

```
┌──────────────────────────┐
│  1. Camera Screen        │  ← Selfie / Back camera mode
└────────────┬─────────────┘
             │ capture
             ▼
┌──────────────────────────┐
│  2. Take Photo           │  ← Front or back camera
└────────────┬─────────────┘
             │ raw image
             ▼
┌──────────────────────────┐
│  3. Auto Crop Face       │  ← Crop to face region
└────────────┬─────────────┘
             │ cropped face
             ▼
┌──────────────────────────┐
│  4. ML Processing        │  ← On-device, runs in background
│   • Face / No-Face check │
│   • Artist match         │
└────────────┬─────────────┘
             │ match result
             ▼
┌──────────────────────────┐
│  5. Result Screen        │  ← Show user face + matched artist
└────────────┬─────────────┘
             │ user taps "Generate Mix" (optional)
             ▼
┌──────────────────────────┐
│  6. AI API Call          │  ← Generate blended face photo
└────────────┬─────────────┘
             │ generated image
             ▼
┌──────────────────────────┐
│  7. Show & Download      │  ← Display result, save to Photos
└──────────────────────────┘
```

---

## Key Components

| Component | Responsibility |
|-----------|----------------|
| `HomeView` | Camera UI, mode picker (Selfie / Full Body), shutter |
| `CameraManager` | Manages AVFoundation session, front/back camera switching |
| `FaceCropService` | Crops face region from captured photo (Vision framework) |
| `FaceMLModel` | On-device CoreML model — face detection + artist matching |
| `MatchResultView` | Displays user face alongside matched artist + score |
| `AIGenerationService` | Calls AI image API with user face + artist photo |
| `GeneratedResultView` | Shows blended photo with download-to-Photos action |
