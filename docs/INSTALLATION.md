# Installation and operation

## Requirements
- Mac with Xcode and an iOS SDK compatible with the test device.
- Physical iPhone with rear camera; rear LiDAR hardware and a supported AVFoundation depth format for LiDAR mode.
- Apple account for development signing, USB data cable or previously paired wireless debugging.
- Optional phone XR headset with secure fit and unobstructed camera and LiDAR apertures. Zapbox fit and optical calibration are not established by the pilot.

## Fresh installation
Open `NightSight.xcodeproj`, select the NightSight target, set your team in Signing & Capabilities and select the physical device. The project uses generated Info.plist, `NSCameraUsageDescription`, `AppIcon`, landscape right, automatic signing, and Swift 5 language mode. No signing certificates or personal team identifiers are bundled. Use a unique bundle identifier if the original identifier is not available to your team. Build with Cmd+B; run with Cmd+R. The simulator may compile but cannot demonstrate real LiDAR.

## Existing installation
Back up your previous `ContentView.swift` outside your target. Copy the provided `NightSight/ContentView.swift` into your existing ContentView file. Keep your existing App entry point, asset catalog and signing settings. Do not add a second App entry point. Verify the App Icon field is `AppIcon`. Build and run.

## Controls
Select Camera or LiDAR, then Start camera. Stop capture before changing test conditions if necessary. Sensor changes stop capture; restart using Start camera. Camera mode: enable Auto exposure, or disable it and adjust Manual EV. Noise reduction spans 0–100% on the UI (0–0.08 filter parameter). LiDAR mode: choose palette, range, smoothing and edges; in-range percentage counts samples inside the selected range. The center reading is a single raw center pixel, not the nearest obstacle. Turn on VR for a duplicate side-by-side view; Full screen VR hides controls, and tapping the display exits immersive mode. Remove the headset before interacting if the display is uncomfortable or unreliable.

## Troubleshooting
| Symptom | Action |
|---|---|
| No provisioning profile | Select a physical device as run destination and verify team/automatic signing; retry. |
| Untrusted developer | Trust only your own development certificate in Settings → General → VPN & Device Management if prompted. |
| Camera permission denied | Enable Camera for NightSight in iPhone Settings. |
| LiDAR unavailable | Verify device hardware and a compatible depth format; use Camera mode if unavailable. |
| Blank or stale feed | Stop using the display, remove headset, then restart capture. Inspect permissions and Xcode logs. |
| Placeholder icon | Verify target AppIcon setting, clean build folder and reinstall if necessary. |
| Yellow deprecation warnings | The tested source retains legacy orientation and SwiftUI onChange APIs; modernization requires regression testing. |

## Command-line build (macOS only)
```sh
xcodebuild -project NightSight.xcodeproj -scheme NightSight -configuration Debug -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build
```
This checks a device build without signing; use Xcode for actual installation. The repository does not include an IPA or an App Store release.
