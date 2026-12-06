import AVFoundation
import SwiftUI
import UIKit

/// The capture engine, from Flicker Lab. One session, the rear main (wide) camera only.
///
/// Every press asks for two files at once: the Bayer RAW (the sensor's own data) and Apple's processed HEIC as a
/// safety copy. Both wait in the app until Monday, then the photo develops from the RAW and both are deleted.
/// Bayer RAW needs a single physical camera, which is why it's the wide camera and never the virtual multi-camera.
/// Zero shutter lag and responsive capture are on where the phone supports them, so the shutter fires when pressed.
///
/// Exposure guardrails (December 2): every frame is captured a third of a stop under for highlight headroom, undone
/// in the develop, and the shutter never goes slower than 1/15 s, so hand-held frames stay sharp in dim light.
final class Camera: NSObject, ObservableObject, @unchecked Sendable {
    static let headroom: Float = -1.0 / 3
    static let slowestShutter = CMTime(value: 1, timescale: 15)

    enum Status: Equatable { case starting, ready, denied, failed }

    let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private let queue = DispatchQueue(label: "flecker.camera")
    private var device: AVCaptureDevice?
    private var rotation: AVCaptureDevice.RotationCoordinator?
    private var inFlight: [Int64: PhotoCapture] = [:]
    private var configured = false

    @Published var status: Status = .starting
    /// True for the instant the shutter fires, for the viewfinder's blink.
    @Published var blink = false

    // MARK: Session

    func start() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            queue.async { self.configure() }
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { ok in
                if ok { self.queue.async { self.configure() } } else { DispatchQueue.main.async { self.status = .denied } }
            }
        default:
            status = .denied
        }
    }

    func stop() { queue.async { if self.session.isRunning { self.session.stopRunning() } } }

    func resume() { queue.async { if self.configured && !self.session.isRunning { self.session.startRunning() } } }

    private func configure() {
        #if targetEnvironment(simulator)
        // The simulator has no camera: a stand-in frame is drawn for each press (see shoot), to check the flow.
        configured = true
        DispatchQueue.main.async { self.status = .ready }
        return
        #endif
        if configured { if !session.isRunning { session.startRunning() }; return }
        session.beginConfiguration()
        session.sessionPreset = .photo
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input), session.canAddOutput(output) else {
            session.commitConfiguration()
            InternalLog.note("camera: couldn't set up the wide camera")
            DispatchQueue.main.async { self.status = .failed }
            return
        }
        session.addInput(input)
        session.addOutput(output)
        output.maxPhotoQualityPrioritization = .quality
        // 12 MP: the size Bayer RAW comes in.
        let sizes = device.activeFormat.supportedMaxPhotoDimensions
        if let twelve = sizes.filter({ $0.width <= 4032 }).max(by: { Int($0.width) * Int($0.height) < Int($1.width) * Int($1.height) }) {
            output.maxPhotoDimensions = twelve
        }
        if output.isZeroShutterLagSupported { output.isZeroShutterLagEnabled = true }
        if output.isResponsiveCaptureSupported && output.isZeroShutterLagEnabled { output.isResponsiveCaptureEnabled = true }
        if output.isFastCapturePrioritizationSupported && output.isResponsiveCaptureEnabled { output.isFastCapturePrioritizationEnabled = true }
        session.commitConfiguration()

        self.device = device
        rotation = AVCaptureDevice.RotationCoordinator(device: device, previewLayer: nil)
        configured = true
        session.startRunning()
        applyGuardrails(device)
        DispatchQueue.main.async { self.status = .ready }
    }

    /// The headroom bias and the slowest shutter. Set after the session starts, since a format change resets them.
    private func applyGuardrails(_ d: AVCaptureDevice) {
        guard (try? d.lockForConfiguration()) != nil else { return }
        d.setExposureTargetBias(min(max(Self.headroom, d.minExposureTargetBias), d.maxExposureTargetBias), completionHandler: nil)
        let f = d.activeFormat
        if CMTimeCompare(Self.slowestShutter, f.maxExposureDuration) <= 0 && CMTimeCompare(Self.slowestShutter, f.minExposureDuration) >= 0 {
            d.activeMaxExposureDuration = Self.slowestShutter
        }
        d.unlockForConfiguration()
    }

    /// Tap to focus and meter. `point` is in device coordinates (0…1).
    func focus(at point: CGPoint) {
        queue.async {
            guard let d = self.device, (try? d.lockForConfiguration()) != nil else { return }
            if d.isFocusPointOfInterestSupported && d.isFocusModeSupported(.autoFocus) {
                d.focusPointOfInterest = point
                d.focusMode = .autoFocus
            }
            if d.isExposurePointOfInterestSupported && d.isExposureModeSupported(.autoExpose) {
                d.exposurePointOfInterest = point
                d.exposureMode = .autoExpose
            }
            d.isSubjectAreaChangeMonitoringEnabled = true
            d.unlockForConfiguration()
        }
    }

    // MARK: Shooting

    func shoot(number: Int, completion: @escaping (Shot?) -> Void) {
        #if targetEnvironment(simulator)
        queue.async {
            let id = UUID(), name = id.uuidString + ".jpg"
            let size = CGSize(width: 1512, height: 2016)
            let hue = CGFloat((number * 37) % 100) / 100
            let image = UIGraphicsImageRenderer(size: size).image { ctx in
                let colors = [UIColor(hue: hue, saturation: 0.35, brightness: 0.85, alpha: 1).cgColor,
                              UIColor(hue: (hue + 0.15).truncatingRemainder(dividingBy: 1), saturation: 0.5, brightness: 0.35, alpha: 1).cgColor]
                let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors as CFArray, locations: [0, 1])!
                ctx.cgContext.drawLinearGradient(g, start: .zero, end: CGPoint(x: size.width, y: size.height), options: [])
                UIColor(white: 1, alpha: 0.5).setFill()
                ctx.cgContext.fillEllipse(in: CGRect(x: 300, y: 500 + CGFloat(number) * 40, width: 700, height: 700))
            }
            if let data = image.jpegData(compressionQuality: 0.9), let url = Files.frame(name), Files.write(data, to: url) {
                DispatchQueue.main.async { completion(Shot(id: id, rawFile: nil, processedFile: name, exposureBias: 0)) }
            } else {
                DispatchQueue.main.async { completion(nil) }
            }
        }
        return
        #endif
        queue.async {
            let processedCodec: AVVideoCodecType = self.output.availablePhotoCodecTypes.contains(.hevc) ? .hevc : .jpeg
            let processed: [String: Any] = [AVVideoCodecKey: processedCodec]
            let settings: AVCapturePhotoSettings
            if let raw = self.output.availableRawPhotoPixelFormatTypes.first(where: { AVCapturePhotoOutput.isBayerRAWPixelFormat($0) }) {
                settings = AVCapturePhotoSettings(rawPixelFormatType: raw, processedFormat: processed)
                settings.photoQualityPrioritization = .speed          // Bayer RAW requires .speed
            } else {
                settings = AVCapturePhotoSettings(format: processed)
                settings.photoQualityPrioritization = .balanced
            }
            settings.maxPhotoDimensions = self.output.maxPhotoDimensions
            settings.flashMode = .off
            if let connection = self.output.connection(with: .video), let r = self.rotation {
                let angle = r.videoRotationAngleForHorizonLevelCapture
                if connection.isVideoRotationAngleSupported(angle) { connection.videoRotationAngle = angle }
            }
            let id = settings.uniqueID
            let bias = self.device?.exposureTargetBias ?? Self.headroom
            let capture = PhotoCapture(number: number, bias: bias,
                                       processedExtension: processedCodec == .hevc ? "heic" : "jpg",
                                       willCapture: { DispatchQueue.main.async { self.flashBlink() } },
                                       done: { shot in
                self.queue.async { self.inFlight[id] = nil }
                DispatchQueue.main.async { completion(shot) }
            })
            self.inFlight[id] = capture
            InternalLog.note("capture: asked, session running \(self.session.isRunning), raw \(settings.rawPhotoPixelFormatType != 0)")
            self.output.capturePhoto(with: settings, delegate: capture)
        }
    }

    private func flashBlink() {
        blink = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) { self.blink = false }
    }
}

/// One press of the shutter. Collects the RAW and the processed file, writes each in one step, then hands back the shot.
final class PhotoCapture: NSObject, AVCapturePhotoCaptureDelegate {
    let id = UUID()
    let number: Int
    let bias: Float
    let processedExtension: String
    let willCapture: () -> Void
    let done: (Shot?) -> Void
    private var rawName: String?
    private var processedName: String?

    init(number: Int, bias: Float, processedExtension: String, willCapture: @escaping () -> Void, done: @escaping (Shot?) -> Void) {
        self.number = number
        self.bias = bias
        self.processedExtension = processedExtension
        self.willCapture = willCapture
        self.done = done
    }

    func photoOutput(_ output: AVCapturePhotoOutput, willCapturePhotoFor resolvedSettings: AVCaptureResolvedPhotoSettings) {
        willCapture()
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard error == nil, let data = photo.fileDataRepresentation() else {
            InternalLog.note("capture: \(photo.isRawPhoto ? "raw" : "processed") failed, \(error.map { String(describing: $0) } ?? "no data")")
            return
        }
        let stem = id.uuidString
        let name = stem + (photo.isRawPhoto ? ".dng" : "." + processedExtension)
        if let url = Files.frame(name), Files.write(data, to: url) {
            if photo.isRawPhoto { rawName = name } else { processedName = name }
        } else {
            InternalLog.note("capture: couldn't write \(name)")
        }
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishCaptureFor resolvedSettings: AVCaptureResolvedPhotoSettings, error: Error?) {
        if let error { InternalLog.note("capture: finished with \(String(describing: error))") }
        guard rawName != nil || processedName != nil else { done(nil); return }
        done(Shot(id: id, rawFile: rawName, processedFile: processedName, exposureBias: bias))
    }
}

/// The viewfinder: the plain scene, never the developed look.
struct Viewfinder: UIViewRepresentable {
    let session: AVCaptureSession
    var onTap: (CGPoint) -> Void

    final class PreviewView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var preview: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
        var onTap: ((CGPoint) -> Void)?

        override func layoutSubviews() {
            super.layoutSubviews()
            if let c = preview.connection, c.isVideoRotationAngleSupported(90), c.videoRotationAngle != 90 { c.videoRotationAngle = 90 }
        }

        @objc func tapped(_ g: UITapGestureRecognizer) {
            onTap?(preview.captureDevicePointConverted(fromLayerPoint: g.location(in: self)))
        }
    }

    func makeUIView(context: Context) -> PreviewView {
        let v = PreviewView()
        v.preview.session = session
        v.preview.videoGravity = .resizeAspectFill
        v.backgroundColor = .black
        v.onTap = onTap
        v.addGestureRecognizer(UITapGestureRecognizer(target: v, action: #selector(PreviewView.tapped(_:))))
        return v
    }

    func updateUIView(_ v: PreviewView, context: Context) { v.onTap = onTap }
}
