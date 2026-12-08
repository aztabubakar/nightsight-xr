# Package provenance

Source baseline: the supplied `NightSight-XR-v0.4.zip`, `ContentView.swift` member. SHA-256 of original member: `ac39722a589e95b9c0d0321dfc331e0761de0c1c932c9336e1f6b79a06098ddf`.

The capture and rendering algorithms are unchanged. Exactly two UI strings were replaced: the immersive amber legend now describes experimental status, and the main footer now describes the prototype as an experimental vision aid while retaining the navigation/driving restriction and full-screen exit instruction. A new minimal SwiftUI app entry, Xcode project, app icon catalog and shared scheme were constructed for a self-contained repository; the original complete developer project was not supplied. The 1024×1024 RGB icon was reused from the supplied corrected asset. No team ID or credentials included. iOS 17.0 and Swift 5 language mode are packaging choices; minimum-device compatibility is not validated.

The original v0.4 app was demonstrated on a physical iPhone. This repackaging is checked for Swift syntax, asset metadata, project property-list syntax and archive integrity, not for iOS SDK compilation or signed installation. See `TESTING.md` for evidence and verification steps.
