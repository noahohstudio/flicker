import AVFoundation
import SwiftUI
import UIKit

/// The capture engine. One session, the rear main (wide) camera only.
///
/// Every press asks for two files at once: the Bayer RAW (the sensor's own data, 12 MP on the iPhone 17) and
/// Apple's processed HEIC as a safety copy. Bayer RAW needs a single physical camera, which is why it's the wide
/// camera and never the virtual multi-camera device. Responsive capture and zero shutter lag are on where the
/// phone supports them, so the shutter fires when you press it.
///
/// Exposure guardrails: every frame is captured a third of a stop under (highlight headroom, undone in the
/// develop), and the shutter never goes slower than 1/15 s, so hand-held frames stay sharp in dim light. The
/// exposure dial is the film's exposure: it changes how the frame develops, never the capture.
final class Camera: NSObject, ObservableObject {
    /// The capture's fixed bias. The develop adds it back.
    static let headroom: Float = -1.0 / 3
    /// The slowest shutter the camera may pick.
    static let slowestShutter = CMTime(value: 1, timescale: 15)

    enum Status: Equatable { case starting, ready, denied, failed(String) }

    let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private let queue = DispatchQueue(label: "flicker.camera")
    private var device: AVCaptureDevice?
    private var rotation: AVCaptureDevice.RotationCoordinator?
    private var inFlight: [Int64: PhotoCapture] = [:]
    private var configured = false

    @Published var status: Status = .starting
    @Published var rawAvailable = false
    @Published var saving = 0
    @Published var flash = false
    /// The film exposure chosen on the dial, in EV. Stored with each frame; the capture doesn't change.
    @Published var filmExposure: Float = 0
    let filmRange: ClosedRange<Float> = -2...2
    /// The scene's brightness as the meter reads it, EV at ISO 100. Updated twice a second.
    @Published var sceneEV: Double?
    @Published var formatNote = ""
    private var meterTimer: Timer?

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
        if configured { if !session.isRunning { session.startRunning() }; return }
        session.beginConfiguration()
        session.sessionPreset = .photo
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input), session.canAddOutput(output) else {
            session.commitConfiguration()
            DispatchQueue.main.async { self.status = .failed("The rear camera isn't available.") }
            return
        }
        session.addInput(input)
        session.addOutput(output)
        output.maxPhotoQualityPrioritization = .quality
        // 12 MP: the size Bayer RAW comes in, and plenty for a 12-frame roll.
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
        let raw = output.availableRawPhotoPixelFormatTypes.contains { AVCapturePhotoOutput.isBayerRAWPixelFormat($0) }
        let dims = output.maxPhotoDimensions
        session.startRunning()
        applyGuardrails(device)
        DispatchQueue.main.async {
            self.rawAvailable = raw
            self.formatNote = (raw ? "Bayer RAW + HEIC" : "HEIC only (no RAW on this camera)") + " · \(dims.width)×\(dims.height)"
            self.status = .ready
            self.meterTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in self?.readMeter() }
        }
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

    /// Scene brightness from what the camera is doing right now: aperture, shutter, ISO, the bias, and how far the
    /// current exposure is from its target. The same sum as `CaptureInfo.sceneEV100`.
    private func readMeter() {
        guard let d = device, session.isRunning else { return }
        let t = CMTimeGetSeconds(d.exposureDuration)
        guard t > 0, d.iso > 0 else { return }
        let n = Double(d.lensAperture)
        sceneEV = log2(n * n / t) - log2(Double(d.iso) / 100) + Double(d.exposureTargetBias) + Double(d.exposureTargetOffset)
    }

    // MARK: Controls

    /// The film's exposure, in thirds of a stop. Only the develop uses it.
    func setFilmExposure(_ value: Float) {
        filmExposure = min(max((value * 3).rounded() / 3, filmRange.lowerBound), filmRange.upperBound)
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

    /// Back to continuous focus and exposure when the scene changes after a tap.
    func resetFocus() {
        queue.async {
            guard let d = self.device, (try? d.lockForConfiguration()) != nil else { return }
            if d.isFocusModeSupported(.continuousAutoFocus) { d.focusMode = .continuousAutoFocus }
            if d.isExposureModeSupported(.continuousAutoExposure) { d.exposureMode = .continuousAutoExposure }
            d.unlockForConfiguration()
        }
    }

    // MARK: Shooting

    func shoot(number: Int, stockID: String, completion: @escaping (ShotFrame?) -> Void) {
        let film = filmExposure
        DispatchQueue.main.async { self.saving += 1 }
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
            let capture = PhotoCapture(number: number, stockID: stockID, bias: bias, filmExposure: film,
                                       processedExtension: processedCodec == .hevc ? "heic" : "jpg",
                                       willCapture: { DispatchQueue.main.async { self.blink() } },
                                       done: { frame in
                self.queue.async { self.inFlight[id] = nil }
                DispatchQueue.main.async { self.saving -= 1; completion(frame) }
            })
            self.inFlight[id] = capture
            self.output.capturePhoto(with: settings, delegate: capture)
        }
    }

    private func blink() {
        flash = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) { self.flash = false }
    }
}

/// One press of the shutter. Collects the RAW and the processed file, writes each in one step, then hands back
/// the frame.
final class PhotoCapture: NSObject, AVCapturePhotoCaptureDelegate {
    let id = UUID()
    let number: Int
    let stockID: String
    let bias: Float
    let filmExposure: Float
    let processedExtension: String
    let willCapture: () -> Void
    let done: (ShotFrame?) -> Void
    private var rawName: String?
    private var processedName: String?

    init(number: Int, stockID: String, bias: Float, filmExposure: Float, processedExtension: String,
         willCapture: @escaping () -> Void, done: @escaping (ShotFrame?) -> Void) {
        self.number = number
        self.stockID = stockID
        self.bias = bias
        self.filmExposure = filmExposure
        self.processedExtension = processedExtension
        self.willCapture = willCapture
        self.done = done
    }

    func photoOutput(_ output: AVCapturePhotoOutput, willCapturePhotoFor resolvedSettings: AVCaptureResolvedPhotoSettings) {
        willCapture()
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard error == nil, let data = photo.fileDataRepresentation() else { return }
        let stem = String(format: "%04d", number) + "-" + id.uuidString.prefix(8)
        if photo.isRawPhoto {
            let name = stem + ".dng"
            if Storage.write(data, name: name) { rawName = name }
        } else {
            let name = stem + "." + processedExtension
            if Storage.write(data, name: name) { processedName = name }
        }
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishCaptureFor resolvedSettings: AVCaptureResolvedPhotoSettings, error: Error?) {
        guard rawName != nil || processedName != nil else { done(nil); return }
        done(ShotFrame(id: id, number: number, capturedAt: Date(), rawFile: rawName, processedFile: processedName,
                       stockID: stockID, exposureBias: bias, filmExposure: filmExposure))
    }
}

/// The viewfinder: the plain scene, never the developed look.
struct CameraPreview: UIViewRepresentable {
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
