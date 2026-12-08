# Safety, limitations and privacy

NightSight is experimental assistive vision research software. It does not restore biological night vision, diagnose or treat an eye condition, or establish safe independent mobility. Use controlled stationary evaluation with another person nearby. Do not use it to guide navigation, drive, operate machinery, negotiate stairs or otherwise depend on it in hazardous settings. Remove the headset immediately if the image freezes, becomes unreliable or causes discomfort. Keep conventional accessibility aids available.

## Known limitations
- Visible-light camera enhancement needs light; gain cannot recover information that was not captured. Denoise and long exposure can blur motion or obscure fine details. Glare, clipping and reflections remain.
- LiDAR supplies depth estimates rather than natural color or texture. Glass, mirrors, edges, occlusion, surface reflectance and range can affect readings. Unknown pixels do not mean empty space. Even apparently valid depth can be wrong.
- A 5 m cutoff is a display setting, not a guaranteed sensor range. Depth coverage is not accuracy. Center distance does not measure the nearest obstacle.
- Temporal smoothing can lag; frame age is measured from callback receipt, not the original exposure or display time. No validated fail-safe, obstacle detection or hazard alert system.
- Dual-eye display repeats the same image. Natural vision is obstructed by many headsets; calibration, visual comfort, field of view and depth perception are unverified. Bright display, eyestrain, dizziness or nausea are possible.
- No clinical, regulatory or medical-device clearance claim is made. Further validation and regulatory assessment may be required for intended commercial uses.

## Privacy and security
The pilot requests camera permission. The supplied code processes frames on the device; it contains no networking, analytics SDK, persistent video recording, cloud account or server upload logic. It does not request microphone or location permissions. The code publishes the latest frame in memory to render it. iOS or user-initiated screenshots, recordings and debugging tools are outside this app-level behavior. The public package excludes personal photos and signing credentials. Do not commit provisioning profiles, private keys, account details or identifiable captures.

## Public release
Review rights to code, branding and screenshots before publishing. Consider patent counsel before making technical details public, since public disclosure can affect patent rights. The code is released under the MIT License (see [LICENSE](../LICENSE)). No patent status is asserted by this package.
