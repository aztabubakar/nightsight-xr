import SwiftUI
import AVFoundation
import CoreImage
import Combine
import UIKit

final class NightCamera: NSObject, ObservableObject, AVCaptureVideoDataOutputSampleBufferDelegate, AVCaptureDepthDataOutputDelegate, @unchecked Sendable {
    @Published var frame: UIImage?
    @Published var status = "Starting camera…"
    @Published var lastFrame = Date.distantPast
    private let session = AVCaptureSession()
    private let queue = DispatchQueue(label: "com.oursighttech.camera")
    private let context = CIContext()
    private var exposure: Float = 1.5
    private var automatic = true
    private var denoise: Float = 0.035
    private var adaptiveEV: Float = 0
    private var frameCount = 0
    private let colorSpace = CGColorSpace(name: CGColorSpace.linearSRGB)!
    @Published var appliedEV: Float = 0

    func setAuto(_ enabled: Bool) {
        queue.async { self.automatic = enabled; self.frameCount = 0 }
    }
    func setNoise(_ value: Double) {
        queue.async { self.denoise = Float(value) }
    }
    private var configured = false
    private var lidar = false
    private var palette = "Green"
    private var range: Float = 5
    private var previousDepth: [Float] = []
    private var previousWidth = 0
    private var previousHeight = 0
    private var previousTime = Date.distantPast
    private var smoothing = true
    private var edges = true
    func setDepthEnhancement(smooth: Bool, edges: Bool) {
        queue.async {
            self.smoothing = smooth; self.edges = edges
            self.previousDepth.removeAll()
        }
    }
    @Published var coverage = 0
    @Published var centerDepth = "—"

    func setDepthStyle(_ style: String, range: Double) {
        queue.async { self.palette = style; self.range = Float(range); self.previousDepth.removeAll() }
    }
    func selectLiDAR(_ enabled: Bool) {
        queue.async {
            self.active = false
            self.previousDepth.removeAll()
            self.lock.lock(); self.generation += 1; self.lock.unlock()
            if self.session.isRunning { self.session.stopRunning() }
            self.session.beginConfiguration()
            self.session.outputs.forEach { self.session.removeOutput($0) }
            self.session.inputs.forEach { self.session.removeInput($0) }
            self.session.commitConfiguration()
            self.configured = false
            self.previousDepth.removeAll()
            self.lidar = enabled
            DispatchQueue.main.async {
                self.frame = nil; self.lastFrame = .distantPast
                self.coverage = 0; self.centerDepth = "—"
                self.status = "Ready"
            }
        }
    }
    private var active = false
    private let lock = NSLock()
    private var pending = false
    private var generation = 0

    func setExposure(_ value: Double) {
        queue.async { self.exposure = Float(value) }
    }
    func start() {
        queue.async {
            self.lock.lock(); let token = self.generation; self.lock.unlock()
            AVCaptureDevice.requestAccess(for: .video) { allowed in
                self.queue.async {
                    self.lock.lock(); let valid = token == self.generation; self.lock.unlock()
                    guard valid else { return }
                    if allowed { self.configure() }
                    else { DispatchQueue.main.async { self.status = "Camera permission denied. Enable it in Settings." } }
                }
            }
        }
    }
    private func configure() {
        if configured { active = true; if !session.isRunning { session.startRunning() }; return }
        if lidar { configureLiDAR(); return }
        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: camera) else {
            DispatchQueue.main.async { self.status = "Rear camera unavailable." }; return
        }
        session.beginConfiguration()
        if session.canSetSessionPreset(.hd1280x720) { session.sessionPreset = .hd1280x720 }
        let output = AVCaptureVideoDataOutput()
        output.alwaysDiscardsLateVideoFrames = true
        output.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
        guard session.canAddInput(input), session.canAddOutput(output) else {
            session.commitConfiguration()
            DispatchQueue.main.async { self.status = "Camera configuration failed." }; return
        }
        session.addInput(input)
        session.addOutput(output)
        output.setSampleBufferDelegate(self, queue: queue)
        if let connection = output.connection(with: .video), connection.isVideoOrientationSupported {
            connection.videoOrientation = .landscapeRight
        }
        session.commitConfiguration()
        do {
            try camera.lockForConfiguration()
            if camera.isExposureModeSupported(.continuousAutoExposure) {
                camera.exposureMode = .continuousAutoExposure
            }
            camera.unlockForConfiguration()
        } catch { /* Keep the device's default exposure configuration. */ }
        configured = true
        active = true
        session.startRunning()
    }
    private func configureLiDAR() {
        guard let device = AVCaptureDevice.default(.builtInLiDARDepthCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: device) else {
            DispatchQueue.main.async { self.status = "LiDAR unavailable on this device" }; return
        }
        let formats = device.formats.filter { !$0.supportedDepthDataFormats.isEmpty }
        let candidates = formats.sorted {
            abs(Int(CMVideoFormatDescriptionGetDimensions($0.formatDescription).width) - 1280) <
            abs(Int(CMVideoFormatDescriptionGetDimensions($1.formatDescription).width) - 1280)
        }
        guard let format = candidates.first(where: { f in f.supportedDepthDataFormats.contains {
            let t = CMFormatDescriptionGetMediaSubType($0.formatDescription)
            return t == kCVPixelFormatType_DepthFloat16 || t == kCVPixelFormatType_DepthFloat32
        }}), let depthFormat = format.supportedDepthDataFormats.first(where: {
            let t = CMFormatDescriptionGetMediaSubType($0.formatDescription)
            return t == kCVPixelFormatType_DepthFloat16 || t == kCVPixelFormatType_DepthFloat32
        }) else {
            DispatchQueue.main.async { self.status = "No compatible depth format" }; return
        }
        session.beginConfiguration()
        session.sessionPreset = .inputPriority
        let video = AVCaptureVideoDataOutput()
        video.alwaysDiscardsLateVideoFrames = true
        let depth = AVCaptureDepthDataOutput()
        depth.isFilteringEnabled = false // Keep missing samples visible rather than filling holes.
        depth.alwaysDiscardsLateDepthData = true
        guard session.canAddInput(input) else {
            session.commitConfiguration(); DispatchQueue.main.async { self.status = "LiDAR input failed" }; return
        }
        session.addInput(input)
        do {
            try device.lockForConfiguration()
            device.activeFormat = format
            device.activeDepthDataFormat = depthFormat
            device.unlockForConfiguration()
        } catch {
            session.removeInput(input); session.commitConfiguration()
            DispatchQueue.main.async { self.status = "LiDAR format failed" }; return
        }
        guard session.canAddOutput(video), session.canAddOutput(depth) else {
            session.removeInput(input); session.commitConfiguration()
            DispatchQueue.main.async { self.status = "LiDAR outputs unavailable" }; return
        }
        session.addOutput(video)
        session.addOutput(depth)
        depth.setDelegate(self, callbackQueue: queue)
        if let connection = depth.connection(with: .depthData), connection.isVideoOrientationSupported {
            connection.videoOrientation = .landscapeRight
        }
        if let connection = video.connection(with: .video), connection.isVideoOrientationSupported {
            connection.videoOrientation = .landscapeRight
        }
        session.commitConfiguration()
        configured = true; active = true
        session.startRunning()
    }

    func depthDataOutput(_ output: AVCaptureDepthDataOutput, didOutput depthData: AVDepthData,
                         timestamp: CMTime, connection: AVCaptureConnection) {
        guard active, lidar else { return }
        lock.lock()
        if pending { lock.unlock(); return }
        pending = true; let token = generation; lock.unlock()
        let receivedAt = Date()
        let map = depthData.converting(toDepthDataType: kCVPixelFormatType_DepthFloat32).depthDataMap
        CVPixelBufferLockBaseAddress(map, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(map, .readOnly) }
        let w = CVPixelBufferGetWidth(map), h = CVPixelBufferGetHeight(map)
        guard let base = CVPixelBufferGetBaseAddress(map), w > 0, h > 0 else {
            lock.lock(); pending = false; lock.unlock(); return
        }
        let stride = CVPixelBufferGetBytesPerRow(map)
        // Raw validity is authoritative: never substitute historical data for missing depth.
        var raw = [Float](repeating: .nan, count: w*h)
        var validCount = 0
        for y in 0..<h {
            let row = base.advanced(by: y*stride).assumingMemoryBound(to: Float32.self)
            for x in 0..<w {
                let d = row[x]
                if d.isFinite && d > 0 && d <= range {
                    raw[y*w+x] = d
                    validCount += 1
                }
            }
        }
        let center = raw[(h/2)*w+w/2]
        var filtered = raw
        let recent = receivedAt.timeIntervalSince(previousTime)
        if smoothing && previousWidth == w && previousHeight == h &&
            previousDepth.count == raw.count && recent >= 0 && recent < 0.15 {
            for i in raw.indices {
                let d = raw[i], p = previousDepth[i]
                // Blend only small changes; reset on motion/discontinuities.
                if d.isFinite && p.isFinite && abs(d-p) < min(0.08, d*0.035) {
                    filtered[i] = 0.72*d + 0.28*p
                }
            }
        }
        previousDepth = filtered
        previousWidth = w; previousHeight = h; previousTime = receivedAt
        var rgba = [UInt8](repeating: 255, count: w*h*4)
        func byte(_ v: Float) -> UInt8 { UInt8(max(0, min(255, v))) }
        for y in 0..<h {
            for x in 0..<w {
                let k = y*w+x, i = k*4, d = filtered[k]
                guard d.isFinite else {
                    // Muted amber diagonal hatch: unknown, never clear space.
                    let stripe = (x+y)%9 < 2
                    rgba[i] = stripe ? 150 : 45
                    rgba[i+1] = stripe ? 95 : 29
                    rgba[i+2] = stripe ? 20 : 12
                    continue
                }
                let t = max(0, min(1, 1-d/range))
                var r: Float, g: Float, b: Float
                let light = 35 + 175*t
                if palette == "Gray" { r = light; g = light; b = light }
                else if palette == "Colors" {
                    r = 210*t; g = 150*(1-abs(2*t-1)); b = 210*(1-t)
                } else { r = light*0.16; g = light; b = light*0.34 }
                if edges {
                    // Highlight measured depth discontinuities only. Do not infer missing geometry.
                    var jump: Float = 0
                    if x > 0 && filtered[k-1].isFinite { jump = max(jump, abs(d-filtered[k-1])) }
                    if x+1 < w && filtered[k+1].isFinite { jump = max(jump, abs(d-filtered[k+1])) }
                    if y > 0 && filtered[k-w].isFinite { jump = max(jump, abs(d-filtered[k-w])) }
                    if y+1 < h && filtered[k+w].isFinite { jump = max(jump, abs(d-filtered[k+w])) }
                    let threshold = max(0.07, d*0.035)
                    let strength = min(0.65, max(0, (jump-threshold)/0.35))
                    r += (225-r)*strength; g += (235-g)*strength; b += (225-b)*strength
                }
                rgba[i] = byte(r); rgba[i+1] = byte(g); rgba[i+2] = byte(b)
            }
        }
        let percent = Int(100.0 * Double(validCount)/Double(w*h))
        let centerText = center.isFinite ? String(format: "%.2f m", center) : "Unknown"
        let data = Data(rgba)
        guard let provider = CGDataProvider(data: data as CFData),
              let cg = CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32,
                bytesPerRow: w*4, space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue),
                provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent) else {
            lock.lock(); pending = false; lock.unlock(); return
        }
        let image = UIImage(cgImage: cg)
        DispatchQueue.main.async {
            self.lock.lock(); let valid = token == self.generation; self.pending = false; self.lock.unlock()
            if valid {
                self.frame = percent > 0 ? image : nil; self.lastFrame = receivedAt
                self.coverage = percent; self.centerDepth = centerText
                self.status = percent > 0 ? "Live" : "NO VALID DEPTH — REMOVE HEADSET"
            }
        }
    }

    func stop() {
        queue.async {
            self.active = false
            self.previousDepth.removeAll()
            self.lock.lock(); self.generation += 1; self.lock.unlock()
            if self.session.isRunning { self.session.stopRunning() }
            DispatchQueue.main.async { self.frame = nil; self.lastFrame = .distantPast }
        }
    }
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard active, !lidar, let buffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        lock.lock()
        if pending { lock.unlock(); return }
        pending = true
        let token = generation
        lock.unlock()
        let receivedAt = Date()
        let original = CIImage(cvPixelBuffer: buffer)
        if automatic && frameCount % 6 == 0 {
            let average = original.applyingFilter("CIAreaAverage", parameters: [
                kCIInputExtentKey: CIVector(cgRect: original.extent)
            ])
            var pixel = [Float](repeating: 0, count: 4)
            pixel.withUnsafeMutableBytes { bytes in
                if let address = bytes.baseAddress {
                    context.render(average, toBitmap: address, rowBytes: 16,
                                   bounds: CGRect(x: 0, y: 0, width: 1, height: 1),
                                   format: .RGBAf, colorSpace: colorSpace)
                }
            }
            let luminance = max(0.001, 0.2126 * pixel[0] + 0.7152 * pixel[1] + 0.0722 * pixel[2])
            let target = min(3.0, max(0.0, log2(0.18 / luminance)))
            // Reduce gain rapidly when light increases; brighten gradually.
            let blend: Float = target < adaptiveEV ? 0.8 : 0.25
            adaptiveEV += (target - adaptiveEV) * blend
        }
        frameCount = (frameCount + 1) % 6000
        let ev = automatic ? adaptiveEV : exposure
        let cleaned = denoise > 0 ? original.applyingFilter("CINoiseReduction", parameters: [
            "inputNoiseLevel": denoise, "inputSharpness": 0.35
        ]) : original
        let enhanced = cleaned.applyingFilter("CIExposureAdjust", parameters: [kCIInputEVKey: ev])
        guard let cg = context.createCGImage(enhanced, from: original.extent) else {
            lock.lock(); pending = false; lock.unlock(); return
        }
        let image = UIImage(cgImage: cg)
        DispatchQueue.main.async {
            self.lock.lock(); let valid = token == self.generation; self.pending = false; self.lock.unlock()
            if valid { self.frame = image; self.lastFrame = receivedAt; self.status = "Live"; self.appliedEV = ev }
        }
    }
}

struct ContentView: View {
    @StateObject private var camera = NightCamera()
    @Environment(\.scenePhase) private var scenePhase
    @State private var exposure = 1.5
    @State private var auto = true
    @State private var noise = 0.035
    @State private var vr = false
    @State private var running = false
    @State private var immersive = false
    @State private var lidar = false
    @State private var palette = "Green"
    @State private var depthRange = 5.0
    @State private var smoothDepth = true
    @State private var depthEdges = true

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            TimelineView(.periodic(from: .now, by: 0.15)) { timeline in
                GeometryReader { geo in
                    if running, timeline.date.timeIntervalSince(camera.lastFrame) < 0.75,
                       let frame = camera.frame {
                        HStack(spacing: 0) {
                            eye(frame, width: vr ? geo.size.width / 2 : geo.size.width, height: geo.size.height)
                            if vr { eye(frame, width: geo.size.width / 2, height: geo.size.height) }
                        }
                    } else {
                        let message = running ? (camera.status == "Live" ? "VIDEO UNAVAILABLE — REMOVE HEADSET" : camera.status) : "Camera stopped"
                        HStack(spacing: 0) {
                            warning(message)
                            if vr { warning(message) }
                        }
                    }
                }
            }
            .ignoresSafeArea()
            .contentShape(Rectangle())
            .onTapGesture { if immersive { immersive = false } }

            if immersive && lidar {
                VStack {
                    Spacer()
                    HStack(spacing: 0) {
                        ForEach(0..<2, id: \.self) { _ in
                            Text("Amber = unknown • experimental")
                                .font(.caption2).foregroundStyle(.yellow)
                                .padding(4).background(.black.opacity(0.85))
                                .frame(maxWidth: .infinity)
                        }
                    }
                }.allowsHitTesting(false)
            }
            if !immersive {
                VStack(spacing: 0) {
                    HStack {
                        Text("NightSight XR • v0.4").font(.headline)
                        Spacer()
                        Picker("Sensor", selection: $lidar) {
                            Text("Camera").tag(false)
                            Text("LiDAR").tag(true)
                        }.pickerStyle(.segmented).frame(maxWidth: 220)
                            .onChange(of: lidar) { value in
                                running = false; immersive = false
                                camera.selectLiDAR(value)
                            }
                        Button(running ? "Stop" : "Start camera") {
                            running.toggle()
                            if running { camera.start() } else { camera.stop() }
                        }.buttonStyle(.borderedProminent)
                        Button("Full screen VR") {
                            vr = true
                            immersive = true
                        }.buttonStyle(.bordered)
                        .disabled(!running)
                    }
                    .padding(8).background(.black.opacity(0.85))
                    Spacer(minLength: 0)
                    VStack(spacing: 5) {
                        if lidar {
                            HStack {
                                Picker("Palette", selection: $palette) {
                                    ForEach(["Green", "Gray", "Colors"], id: \.self) { Text($0) }
                                }.pickerStyle(.segmented)
                                Text("In range: \(camera.coverage)% • Center: \(camera.centerDepth)").font(.caption)
                                Toggle("VR", isOn: $vr).fixedSize()
                            }
                            HStack {
                                Text("Range \(depthRange, specifier: "%.1f") m")
                                Slider(value: $depthRange, in: 0.5...5, step: 0.5)
                            }
                            HStack {
                                Toggle("Smooth depth", isOn: $smoothDepth).fixedSize()
                                Spacer()
                                Toggle("Depth edges", isOn: $depthEdges).fixedSize()
                            }.font(.caption)
                            Text("Amber hatch = unknown/out of range • Coverage is not confidence").font(.caption2).foregroundStyle(.yellow)
                        } else {
                        HStack {
                            Toggle("Auto exposure", isOn: $auto).fixedSize()
                                .onChange(of: auto) { value in camera.setAuto(value) }
                            Spacer()
                            Text("\(camera.appliedEV, specifier: "%.1f") EV").monospacedDigit()
                            Toggle("VR", isOn: $vr).fixedSize()
                        }
                        if !auto {
                            HStack {
                                Text("Manual EV")
                                Slider(value: $exposure, in: 0...3, step: 0.1)
                                    .onChange(of: exposure) { value in camera.setExposure(value) }
                            }
                        }
                        HStack {
                            Text("Noise reduction")
                            Slider(value: $noise, in: 0...0.08, step: 0.005)
                                .onChange(of: noise) { value in camera.setNoise(value) }
                            Text("\(Int((noise / 0.08 * 100).rounded()))%")
                                .monospacedDigit().frame(width: 48)
                        }
                        }
                        Text("Experimental vision aid • Not for navigation or driving • Tap screen to exit full screen")
                            .font(.caption2).foregroundStyle(.yellow)
                    }
                    .padding(8).background(.black.opacity(0.85))
                }
                .padding(.horizontal, 8)
            }
        }
        .onChange(of: smoothDepth) { value in camera.setDepthEnhancement(smooth: value, edges: depthEdges) }
        .onChange(of: depthEdges) { value in camera.setDepthEnhancement(smooth: smoothDepth, edges: value) }
        .onChange(of: palette) { value in camera.setDepthStyle(value, range: depthRange) }
        .onChange(of: depthRange) { value in camera.setDepthStyle(palette, range: value) }
        .preferredColorScheme(.dark)
        .statusBarHidden(immersive)
        .persistentSystemOverlays(immersive ? .hidden : .visible)
        .onChange(of: scenePhase) { phase in
            if phase != .active { running = false; immersive = false; camera.stop() }
        }
        .onDisappear { running = false; immersive = false; camera.stop() }
    }

    private func warning(_ message: String) -> some View {
        ZStack {
            Color.black
            Text(message).font(.headline).foregroundStyle(.yellow)
                .multilineTextAlignment(.center).padding()
        }.frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func eye(_ image: UIImage, width: CGFloat, height: CGFloat) -> some View {
        Image(uiImage: image).resizable().scaledToFit()
            .frame(width: width, height: height).background(Color.black).clipped()
    }
}
