import CoreLocation
import CoreImage
import FlickerDevelop
import FlickerRoll
import Photos
import UIKit

/// Develops frames once their Monday has come, with the same engine Flicker Lab and the Mac tools use, then hands
/// each developed photo back so the RAW and Apple's copy can be deleted. One serial queue owns the Developer (it
/// isn't thread-safe). Also makes the small images for the library and saves photos to Photos.
final class Darkroom: @unchecked Sendable {
    static let shared = Darkroom()

    private let developer = Developer()
    private let queue = DispatchQueue(label: "flecker.darkroom", qos: .utility)
    private let sRGB = CGColorSpace(name: CGColorSpace.sRGB)!
    private let thumbs = NSCache<NSString, UIImage>()
    /// Frames developing now, with everyone waiting on each, so a frame asked for twice develops once.
    private var busy: [UUID: [@MainActor (String?, Int) -> Void]] = [:]
    private let lock = NSLock()

    /// Develops one frame at full size into a JPEG in Files.photos. Calls back on the main queue with the file name.
    func develop(_ frame: FlickerRoll.Frame, stockID: String, completion: @escaping @MainActor (String?, Int) -> Void) {
        lock.lock()
        if busy[frame.id] != nil { busy[frame.id]!.append(completion); lock.unlock(); return }
        busy[frame.id] = [completion]
        lock.unlock()

        queue.async {
            let stock = Stock.all.first { $0.id == stockID } ?? .day
            var name: String?
            if let url = Files.frame(frame.rawFile) ?? Files.frame(frame.processedFile),
               let (image, kind) = self.developer.load(url, stock: stock, longEdge: nil) {
                let bias = frame.exposureBias ?? Double(Camera.headroom)
                let exposure = FilmExposure(capture: CaptureInfo.read(url), chosen: 0, captureBias: bias)
                let out = self.developer.develop(image, kind: kind, stock: stock.exposed(exposure), seed: Self.seed(frame.id))
                let file = frame.id.uuidString + ".jpg"
                if let target = Files.photo(file), (try? self.developer.writeJPEG(out, to: target, quality: 0.93)) != nil {
                    name = file
                }
            }
            self.lock.lock(); let waiting = self.busy.removeValue(forKey: frame.id) ?? []; self.lock.unlock()
            DispatchQueue.main.async { MainActor.assumeIsolated { waiting.forEach { $0(name, stock.version) } } }
        }
    }

    /// A small version of a developed photo, for the library's grid.
    func thumbnail(_ file: String, longEdge: CGFloat = 480, completion: @escaping (UIImage?) -> Void) {
        let key = "\(file)-\(Int(longEdge))" as NSString
        if let hit = thumbs.object(forKey: key) { completion(hit); return }
        DispatchQueue.global(qos: .userInitiated).async {
            guard let url = Files.photo(file), let src = CGImageSourceCreateWithURL(url as CFURL, nil) else {
                DispatchQueue.main.async { completion(nil) }; return
            }
            let opts: [CFString: Any] = [kCGImageSourceCreateThumbnailFromImageAlways: true,
                                         kCGImageSourceCreateThumbnailWithTransform: true,
                                         kCGImageSourceThumbnailMaxPixelSize: longEdge]
            let img = CGImageSourceCreateThumbnailAtIndex(src, 0, opts as CFDictionary).map { UIImage(cgImage: $0) }
            if let img { self.thumbs.setObject(img, forKey: key) }
            DispatchQueue.main.async { completion(img) }
        }
    }

    /// A developed photo to save, with when and where it was taken, so it lands in the camera roll at that moment and
    /// place rather than on Monday.
    struct ToSave {
        let file: String
        let taken: Date
        let location: CLLocation?
    }

    /// Saves developed photos to Photos, asking for add-only access the first time (never the whole library).
    func saveToPhotos(_ photos: [ToSave], completion: @escaping @MainActor ([String]) -> Void) {
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            guard status == .authorized || status == .limited else {
                DispatchQueue.main.async { MainActor.assumeIsolated { completion([]) } }
                return
            }
            var saved: [String] = []
            let group = DispatchGroup()
            for photo in photos {
                guard let url = Files.photo(photo.file) else { continue }
                group.enter()
                PHPhotoLibrary.shared().performChanges({
                    let request = PHAssetCreationRequest.forAsset()
                    request.addResource(with: .photo, fileURL: url, options: nil)
                    request.creationDate = photo.taken
                    request.location = photo.location
                }) { ok, _ in
                    if ok { DispatchQueue.main.async { saved.append(photo.file) } }
                    group.leave()
                }
            }
            group.notify(queue: .main) { MainActor.assumeIsolated { completion(saved) } }
        }
    }

    /// Grain differs frame to frame but stays the same for one frame, so a re-develop matches.
    private static func seed(_ id: UUID) -> UInt64 {
        withUnsafeBytes(of: id.uuid) { $0.load(as: UInt64.self) }
    }
}
