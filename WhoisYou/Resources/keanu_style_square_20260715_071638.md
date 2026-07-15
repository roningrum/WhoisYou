# Seedream Image-to-Image Test — Keanu-inspired Square Portrait

**Tanggal:** 2026-07-15 07:16:55

## Input

- Source image: `/Users/aleadr/Desktop/Screenshot 2026-07-15 at 07.13.13.png`
- Source bytes: `340708`
- Source mode: screenshot/reference image

## API

- Base URL: `https://ark.ap-southeast.bytepluses.com/api/v3`
- Endpoint: `POST /images/generations`
- Model: `seedream-4-0-250828`
- Size: `2048x2048`
- Watermark: `false`
- Response format: `url`
- Image input mode used: `data_uri`

> API key intentionally omitted.

## Prompt

```text
Create a square photorealistic portrait based on the reference image. Preserve the exact same person and natural facial identity from the source; do not replace, morph, or copy another person's face. Give the person a Keanu Reeves-inspired cinematic action-star vibe: medium-long dark hair styling, subtle beard/stubble if natural, black tailored jacket, moody studio lighting, confident calm expression, clean dark neutral background. This is for a “who do I resemble” hackathon demo proof image. No text, no watermark.
```

## Output

- File: `/Users/aleadr/Downloads/keanu_style_square_20260715_071638.jpeg`
- Format: `JPEG`
- Dimensions: `2048 × 2048`
- Bytes: `806298`

## Request Attempts

```json
[
  {
    "label": "data_uri",
    "status": 200,
    "ok": true
  }
]
```

## Notes

- Instruction used: preserve the source person’s face/identity; apply only Keanu Reeves-inspired cinematic styling/vibe.
- Intended use: hackathon demo for “mirip siapa” with illustrative proof image.
