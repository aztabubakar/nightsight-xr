# NightSight XR

NightSight is an innovative assistive vision technology designed to help individuals with night blindness (nyctalopia) see better in dark and low-light environments. It uses real-time digital image enhancement, depth-sensing technology and extended reality (XR) to improve visibility in challenging lighting conditions. This repository holds the current iPhone prototype, NightSight XR v0.4, by Oursight Technologies, packaged here as a standalone Xcode project. The longer-term roadmap includes wearable smart glasses and XR headsets. The aim is to improve accessibility, independence and quality of life for people with impaired night vision, including children and young people with night blindness in off-grid, low-light communities.

NightSight is a visual aid. It is not a navigation aid and not a medical device.

## Project README (from the NightSight-Pilot package, unchanged)

# NightSight XR — Pilot

<p align="center"><img src="NightSight/Assets.xcassets/AppIcon.appiconset/NightSight.png" width="132" alt="NightSight app icon"></p>

**Experimental low-light and zero-visible-light vision enhancement for iPhone.**

![Pilot version](https://img.shields.io/badge/pilot-v0.4.0-blue) ![Platform](https://img.shields.io/badge/platform-iOS-black) ![Language](https://img.shields.io/badge/language-Swift-orange)

Developed by **Oursight Technologies** · Project lead: **Azeez Abubakar**

## Overview

NightSight XR is a smartphone-based assistive vision research prototype designed to explore improved visual access for people with night blindness (nyctalopia). It uses the iPhone rear camera for low-light enhancement and the rear LiDAR scanner for real-time depth visualization when visible light is insufficient. A dual-eye display mode is intended for compatible smartphone XR viewers.

**The v0.4 pilot has been installed, tested and demonstrated working on a physical iPhone.** Initial developer-reported experiments showed recognizable object shapes in pitch-dark conditions using LiDAR, and visible scene detail in outdoor nighttime camera tests. These are functional prototype demonstrations, not clinical or navigation validation.

## Features

- Live rear-camera feed and adaptive software exposure (0–3 EV), with manual control.
- Continuous hardware auto exposure where supported and adjustable Core Image noise reduction.
- LiDAR depth visualization in green, grayscale or distance colors.
- Adjustable visualization cutoff (0.5–5 m), in-range sample coverage and center distance.
- Optional conservative temporal depth smoothing and measured depth-edge enhancement.
- Amber hatching for missing or out-of-range depth samples.
- Dual-eye and immersive full-screen viewing; tap the screen to restore controls.
- Stale-frame and missing-depth warnings, capture stop controls, automatic stop when the app becomes inactive.
- On-device processing; no external service, network dependency or API key in the app.

## Pilot demonstrations

| Depth visualization | Immersive dual-eye rendering |
| --- | --- |
| ![LiDAR depth view with rectangular shapes](docs/images/lidar-controls-scene.png) | ![Dual-eye depth scene](docs/images/lidar-immersive-scene.png) |

Cropped from actual v0.4 device screenshots; not simulated imagery. The original controls screenshot reports 90% in-range samples, a 2.50 m center reading and a 5 m cutoff. See [test evidence](docs/TESTING.md) for scope and interpretation.

## Getting started

1. Open `NightSight.xcodeproj` on a Mac with Xcode and an installed iOS SDK supporting your iPhone.
2. Under **NightSight target → Signing & Capabilities**, enable automatic signing and select your own Apple development team. If necessary, change the bundle identifier to a unique value.
3. Connect and unlock your iPhone, trust the Mac, enable Developer Mode if required, and choose the physical phone as the run destination.
4. Press **⌘R**. Grant camera access. If prompted, trust your own developer certificate under iPhone Settings → General → VPN & Device Management.
5. Select **Camera** or **LiDAR**, then **Start camera**. Switching sensors stops the current capture; press Start again.

The project includes the app icon, camera permission and landscape-right orientation. No dependency manager is required. A physical iPhone with a supported rear LiDAR camera is necessary for the depth mode; the simulator cannot validate sensor performance. The packaged deployment target is iOS 17.0 (an engineering configuration, not a tested minimum). Use an Xcode version compatible with your device OS.

For existing NightSight users, replace only `ContentView.swift` in your original project after backing up the prior file. See [installation guide](docs/INSTALLATION.md).

## Documentation

- [Architecture and algorithms](docs/ARCHITECTURE.md)
- [Installation and troubleshooting](docs/INSTALLATION.md)
- [Pilot test evidence and verification plan](docs/TESTING.md)
- [Safety, privacy and limitations](docs/SAFETY_PRIVACY.md)
- [Roadmap](docs/ROADMAP.md)
- [Release history](CHANGELOG.md)
- [Package provenance and checks](docs/PROVENANCE.md)

## Project status

v0.4 is the latest device-tested pilot. Synchronized camera/LiDAR fusion, anti-glare processing, 3D surface shading, true stereoscopic depth and headset-specific optics calibration are future work, not features of this release. This repository is packaged from the previously delivered v0.4 source; the standalone project wrapper and revised warning wording have not yet been rebuilt on macOS.

NightSight XR is an experimental research prototype, not a validated mobility aid or medical treatment. Do not rely on it for driving, navigation or hazardous tasks. See the safety document for detailed constraints.

## Ownership and contributions

Oursight Technologies / Azeez Abubakar. Public visibility alone does not grant an open-source license. No redistribution or modification license has been selected in this package. Contact the project owner before reusing or distributing the software or brand assets. Report defects with reproducible steps and redacted screenshots; do not include credentials or private camera images.

## Original project notes (README.txt from the earlier v0.4 delivery, verbatim)

NightSight XR v0.4 — Oursight Technologies
Replace only ContentView.swift in your existing v0.3 Xcode project. Back up v0.3 outside the project first. Build (Cmd+B) and run on your iPhone (Cmd+R).
Select LiDAR, Start camera. Green, range 5 m, VR off. Toggle Smooth depth and Depth edges to compare independently. Amber hatch marks unknown or out-of-range depth. No missing samples are filled. Coverage and center distance use current raw data. Temporal smoothing blends only small changes in consecutive valid measurements; it can still introduce lag. Depth edges highlight measured distance discontinuities, not recognized objects. Existing camera exposure, denoise and VR modes remain. Hybrid fusion and optical calibration are not included.
Test seated with another person nearby, first with lights on, then off. Compare known objects and distances; check moving objects, invalid areas, and responsiveness. Remove headset if delayed, frozen, or uncomfortable. Not for navigation, stairs or driving. 5 m is a visualization cutoff, not a guaranteed range. Coverage is not confidence or accuracy.
Validation: Swift syntax parse only; no iOS SDK build or physical testing performed for v0.4.

> Note: the earlier notes above say "Swift syntax parse only; no iOS SDK build or physical testing performed for v0.4." The package README and `docs/TESTING.md` later report developer-reported physical iPhone testing of v0.4. Both statements are kept as written. The repackaged standalone Xcode wrapper itself has not been rebuilt or device-tested (see `docs/PROVENANCE.md`).

## License

MIT License. Copyright (c) 2026 Oursight Technologies. See [LICENSE](LICENSE).

> Note: the package README above (under "Ownership and contributions") and `CONTRIBUTING.md` and `docs/SAFETY_PRIVACY.md` say that no open-source license had been selected. The MIT license in this repository was added on the project owner's instruction. Those original statements are left unchanged.
