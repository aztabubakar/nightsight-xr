# Architecture

## Native stack
SwiftUI and Combine manage UI and published state. AVFoundation captures video and depth. Core Image processes camera frames; UIKit and Core Graphics render output. No third-party SDK, ML model or backend is used in this release.

```mermaid
flowchart TD
    UI[SwiftUI controls] --> NC[NightCamera serial capture queue]
    NC --> RGB[Rear wide-angle camera]
    NC --> D[Rear LiDAR depth camera]
    RGB --> E[Core Image exposure and denoise]
    D --> V[Float32 depth validity and range mask]
    V --> S[Optional conservative temporal smoothing]
    S --> P[Palette and optional measured edges]
    E --> M[Main-thread frame publication]
    P --> M
    M --> W[Stale-frame guard and single or dual-eye renderer]
```

Camera and LiDAR are separate, mutually exclusive capture modes. Switching rebuilds the capture session. The LiDAR configuration adds a video output but does not use video frames for fusion. No synchronized RGB/depth pipeline exists yet.

## Camera pipeline
- Requests a back wide-angle camera and 1280×720 preset when supported; actual device format and throughput depend on hardware.
- Enables continuous hardware auto exposure when supported.
- For automatic software EV, samples an area average every six accepted camera frames, renders into linear sRGB float RGBA, and computes luminance `0.2126R + 0.7152G + 0.0722B`, floored at 0.001.
- Target EV = clamp(log2(0.18 / luminance), 0, 3). Adaptive update uses coefficient 0.8 when reducing gain and 0.25 when increasing gain. Manual EV is 0–3.
- `CINoiseReduction` uses adjustable noise level 0–0.08 and sharpness 0.35; then `CIExposureAdjust` applies EV. Strong denoising can obscure details. Global exposure does not suppress glare or recover clipped highlights.

## Depth pipeline
- Discovers `.builtInLiDARDepthCamera`, chooses a compatible video format near width 1280 and the first supported Float16 or Float32 depth format; uses input-priority capture preset.
- Sets `AVCaptureDepthDataOutput.isFilteringEnabled = false` to avoid the optional capture-level filtering, and discards late depth frames. Apple's underlying depth estimates may still contain errors.
- Converts to Float32 depth (meters), uses row stride and marks nonfinite, nonpositive or out-of-range samples invalid. No custom hole filling. The 0.5–5 m slider controls the upper visualization cutoff, not hardware range or minimum sensing distance.
- Optional smoothing uses previous filtered depth only when both values are valid, dimensions match, elapsed receipt time is under 150 ms and absolute change is less than `min(0.08 m, 0.035 × currentDepth)`. Output = 0.72 current + 0.28 previous. Invalid current values remain invalid. Smoothing is not motion-compensated and can lag.
- Palette mapping uses `t = clamp(1 - depth/range, 0, 1)` and light = 35 + 175t. Green, gray and distance-color palettes are available; color is not temperature.
- Optional edge enhancement finds maximum valid-neighbor depth jump in four directions, threshold = max(0.07 m, 0.035 × depth), and blends toward a light edge with strength capped at 0.65. This is a local depth gradient, not object recognition.
- Amber hatching indicates invalid or out-of-range pixels. Coverage is the integer percentage of valid raw samples, not accuracy or confidence. Center distance uses the raw center sample. A zero reported percentage suppresses the frame (including fractional coverage rounded below 1%).

## UI and lifecycle
A serial capture queue handles state and processing. A lock-protected pending flag limits outstanding main-queue image delivery and generation tokens reject stale publications after stop or mode changes. The UI periodically checks freshness (every 0.15 seconds); if receipt age exceeds 0.75 seconds it replaces the last view with a warning. This is a receipt-time watchdog, not measured end-to-end latency or a comprehensive fail-safe. Capture stops on scene inactivity or view disappearance.

VR uses the same aspect-fit image for both eyes, not two distinct perspectives. No calibrated lens distortion, IPD, head tracking, depth reprojection or true stereo. Physical headset evaluation remains pending.

## Files
`NightSight/ContentView.swift`: capture engine, depth rendering, lifecycle and UI. `NightSight/NightSightApp.swift`: SwiftUI app entry. `Assets.xcassets`: application icon. `NightSight.xcodeproj`: standalone build settings and shared scheme.
