# Pilot test record

Developer-reported physical iPhone testing, December 2026. The project lead identified the device as an iPhone 18 Pro Max. These are informal observations, not independently reproduced or instrumented measurements.

| Experiment | Version / conditions | Observed result |
|---|---|---|
| NS-001 | v0.3, pitch-dark indoor environment as reported; 5 m cutoff | 93% and 94% in-range samples in two screenshots; center readings 2.32 m and 3.70 m. Developer reported identifying objects. |
| NS-002 | v0.4, indoor LiDAR, 5 m cutoff | Amber hatch and edge highlighting visible; dual-eye display works; screenshot shows 90% in range, 2.50 m center. Smooth depth and Depth edges enabled. |
| NS-003 | v0.4, nighttime outdoor scenes captured from inside a vehicle | Visible scene details including buildings and vehicles; screenshot EV readouts 2.2, 2.9 and 3.0; noise reduction 100%. Bright light glare, clipped highlights and blur remain. Vehicle motion is not established. |

## Field testing (founder-reported)

The founder reports that NightSight was tested with **100 secondary-school students**, with **parental consent**, through SSforGG (Sustainable Solutions for Green Growth), at:

- Government Day Secondary School, Pakata, Ilorin, Kwara State, Nigeria: 33 students
- Government Girls Grammar School, Okesuna, Ilorin, Kwara State, Nigeria: 33 students
- St. Clare's Anglican Girls Grammar School, Offa, Kwara State, Nigeria: 34 students

Total: 100 students, aged 12–16 (founder-reported). The testing took place in October 2026 (founder-reported).

The students used it to see in low-light conditions to read and study, learn, and stay safe.

This is founder-reported. Structured results (method, measurements) will be published as they are documented. No personal data or images of children are published.

## Evidence
The two images below are crops of the supplied v0.4 screenshots, removing controls and warning overlays for a cleaner demo. They show actual rendered output, not a simulation. Original images remain with the project owner. Camera scenes from the vehicle and personal photos are excluded from the public package for privacy.

![LiDAR rendering crop](images/lidar-controls-scene.png)

![Immersive dual-eye rendering crop](images/lidar-immersive-scene.png)

## Interpretation
The source version v0.4 has been installed and run successfully, with camera and LiDAR results shown in screenshots. No quantitative baseline comparison, calibrated illuminance, accuracy, frame rate, latency, optical calibration, clinical outcome or safety result was supplied. Coverage is not confidence or accuracy. Different scenes mean coverage percentages cannot be used to rank v0.3 vs v0.4. Still images do not prove temporal smoothing effectiveness. Pitch darkness was reported for NS-001; it was not independently measured, and illumination for NS-002 was not separately documented.

## Reproduction checklist (not yet completed for the repackaged project)
1. Build the standalone Xcode project on macOS and install on a supported physical iPhone.
2. Verify Camera mode, automatic/manual EV, and multiple denoise settings using a fixed scene and baseline camera capture.
3. Compare LiDAR against measured distances and known objects at multiple light levels, logging illuminance using a suitable meter; include glass, reflective and low-reflectivity surfaces.
4. Compare smoothing and edge toggles independently; measure valid coverage, distance error, false negatives, flicker, frame rate and camera-to-display latency. Keep unknown areas visible.
5. Check stop, backgrounding, permission denial, mode switching, complete loss of depth, stale feed and thermal behavior. Evaluate headset fit, optics and comfort separately under controlled stationary conditions.
6. Obtain appropriate clinical and safety evaluation before any mobility application. Never test while driving or using the display to guide navigation.

No automated iOS integration test suite or clinical study is included. The new package has not been run on a physical device.
