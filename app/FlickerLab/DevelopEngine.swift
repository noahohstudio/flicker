import CoreImage
import FlickerDevelop
import Photos
import UIKit

/// What to develop from, for comparing.
enum Source: String, CaseIterable, Identifiable {
    case raw = "From RAW"
    case processed = "From Apple's photo"
    case apple = "Apple's photo"
    var id: String { rawValue }
}

/// Runs the FlickerDevelop engine on the phone. One serial queue owns the Developer (it isn't thread-safe).
/// The decoded RAW is kept in memory between slider moves, so only the film chain re-runs.
final class DevelopEngine: @unchecked Sendable {
    static let shared = DevelopEngine()

    let developer = Developer()
    private let queue = DispatchQueue(label: "flicker.develop", qos: .userInitiated)
    private var base: (key: String, image: CIImage, kind: InputKind)?
    private let thumbs = NSCache<NSString, UIImage>()
    private let linear = CGColorSpace(name: CGColorSpace.extendedLinearSRGB)!
    private let sRGB = CGColorSpace(name: CGColorSpace.sRGB)!
    private var captures: [String: CaptureInfo] = [:]
    private let capturesLock = NSLock()

    struct Result { let image: UIImage; let ms: Int }

    // MARK: Exposure

    /// What the camera did for a frame (shutter, ISO, aperture, bias), read once from its EXIF.
    func capture(_ frame: ShotFrame) -> CaptureInfo? {
        guard let url = frame.rawURL ?? frame.processedURL else { return nil }
        capturesLock.lock(); defer { capturesLock.unlock() }
        if let hit = captures[url.lastPathComponent] { return hit }
        let info = CaptureInfo.read(url)
        if let info { captures[url.lastPathComponent] = info }
        return info
    }

    /// The film exposure a frame got: its capture bias undone, the dialled film exposure, and the scene's light.
    func exposure(_ frame: ShotFrame) -> FilmExposure {
        FilmExposure(capture: capture(frame), chosen: Double(frame.chosenExposure), captureBias: Double(frame.exposureBias))
    }

    /// The stock as this frame develops. With the model off, only the capture bias is undone.
    func developing(_ stock: Stock, for frame: ShotFrame, model: Bool) -> Stock {
        if model { return stock.exposed(exposure(frame)) }
        var s = stock
        s.exposure -= Double(frame.exposureBias)
        return s
    }

    // MARK: Developing

    /// Develops a frame. `longEdge` nil means full size. `model` switches the exposure model on or off.
    func render(_ frame: ShotFrame, stock: Stock, source: Source, longEdge: CGFloat?, model: Bool = true,
                completion: @escaping (Result?) -> Void) {
        queue.async {
            let start = CFAbsoluteTimeGetCurrent()
            let out = self.ciImage(frame, stock: stock, source: source, longEdge: longEdge, model: model)
            let ui = out.flatMap { img in
                self.developer.context.createCGImage(img, from: img.extent, format: .RGBA8, colorSpace: self.sRGB).map { UIImage(cgImage: $0) }
            }
            let ms = Int((CFAbsoluteTimeGetCurrent() - start) * 1000)
            DispatchQueue.main.async { completion(ui.map { Result(image: $0, ms: ms) }) }
        }
    }

    /// A small developed version for the grid.
    func thumbnail(_ frame: ShotFrame, stock: Stock, completion: @escaping (UIImage?) -> Void) {
        let key = "\(frame.id)-\(frame.exposureBias)-\(frame.chosenExposure)-\(Tuning.json(stock))" as NSString
        if let hit = thumbs.object(forKey: key) { completion(hit); return }
        queue.async {
            let source: Source = frame.rawURL != nil ? .raw : .processed
            let out = self.ciImage(frame, stock: stock, source: source, longEdge: 360, cache: false)
            let ui = out.flatMap { img in
                self.developer.context.createCGImage(img, from: img.extent, format: .RGBA8, colorSpace: self.sRGB).map { UIImage(cgImage: $0) }
            }
            if let ui { self.thumbs.setObject(ui, forKey: key) }
            DispatchQueue.main.async { completion(ui) }
        }
    }

    /// Develops at full size and saves a JPEG to Photos.
    func saveToPhotos(_ frame: ShotFrame, stock: Stock, source: Source, model: Bool = true, completion: @escaping (String) -> Void) {
        queue.async {
            guard let img = self.ciImage(frame, stock: stock, source: source, longEdge: nil, model: model, cache: false),
                  let data = self.developer.context.jpegRepresentation(of: img, colorSpace: self.sRGB,
                        options: [kCGImageDestinationLossyCompressionQuality as CIImageRepresentationOption: 0.93]) else {
                DispatchQueue.main.async { completion("Couldn't develop this frame.") }
                return
            }
            PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
                guard status == .authorized || status == .limited else {
                    DispatchQueue.main.async { completion("Photos access is off. Settings › Flicker Lab › Photos.") }
                    return
                }
                PHPhotoLibrary.shared().performChanges({
                    PHAssetCreationRequest.forAsset().addResource(with: .photo, data: data, options: nil)
                }) { ok, _ in
                    DispatchQueue.main.async { completion(ok ? "Saved to Photos." : "Couldn't save.") }
                }
            }
        }
    }

    // MARK: On the queue

    private func ciImage(_ frame: ShotFrame, stock: Stock, source: Source, longEdge: CGFloat?, model: Bool = true,
                         cache: Bool = true) -> CIImage? {
        switch source {
        case .apple:
            guard let url = frame.processedURL else { return nil }
            return developer.loadReference(url, longEdge: longEdge)
        case .raw, .processed:
            guard let url = (source == .raw ? frame.rawURL : frame.processedURL) ?? frame.processedURL,
                  let (image, kind) = decoded(url, stock: stock, longEdge: longEdge, cache: cache) else { return nil }
            return developer.develop(image, kind: kind, stock: developing(stock, for: frame, model: model), seed: frame.seed)
        }
    }

    /// Decodes once and keeps the result as half-float linear pixels, so a slider move doesn't decode the RAW
    /// again. The RAW white balance depends on the stock, so it's part of the key.
    private func decoded(_ url: URL, stock: Stock, longEdge: CGFloat?, cache: Bool) -> (CIImage, InputKind)? {
        let key = "\(url.lastPathComponent)|\(stock.nativeKelvin)|\(stock.rawAdaptation)|\(longEdge ?? 0)"
        if cache, let b = base, b.key == key { return (b.image, b.kind) }
        guard let (image, kind) = developer.load(url, stock: stock, longEdge: longEdge) else { return nil }
        guard cache, let cg = developer.context.createCGImage(image, from: image.extent, format: .RGBAh, colorSpace: linear) else {
            return (image, kind)
        }
        let kept = CIImage(cgImage: cg, options: [.colorSpace: linear])
        base = (key, kept, kind)
        return (kept, kind)
    }
}
