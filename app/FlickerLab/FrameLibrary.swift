import Foundation
import SwiftUI

/// Where frames live: Documents/Frames, visible in the Files app (On My iPhone › Flicker Lab), so RAWs can be
/// copied to the Mac for tuning.
enum Storage {
    static let frames: URL = {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let url = docs.appendingPathComponent("Frames", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }()

    static func url(_ name: String?) -> URL? { name.map { frames.appendingPathComponent($0) } }

    /// Writes in one step (temporary file, then a rename), so a crash never leaves half a frame.
    static func write(_ data: Data, name: String) -> Bool {
        do { try data.write(to: frames.appendingPathComponent(name), options: .atomic); return true } catch { return false }
    }
}

/// One shot: the Bayer RAW (DNG) and Apple's processed safety copy (HEIC).
struct ShotFrame: Codable, Identifiable, Hashable {
    let id: UUID
    let number: Int
    let capturedAt: Date
    var rawFile: String?
    var processedFile: String?
    var stockID: String
    /// The bias the capture was taken at (the headroom, −⅓). Before Dec 2 it was the exposure dial itself.
    var exposureBias: Float
    /// The film exposure chosen on the dial. Nil for frames from before Dec 2, whose dial was the capture bias.
    var filmExposure: Float?
    var chosenExposure: Float { filmExposure ?? exposureBias }

    var rawURL: URL? { Storage.url(rawFile) }
    var processedURL: URL? { Storage.url(processedFile) }
    var seed: UInt64 { UInt64(number) &* 2_654_435_761 }
}

@MainActor
final class FrameLibrary: ObservableObject {
    @Published private(set) var frames: [ShotFrame] = []
    private var index: URL { Storage.frames.appendingPathComponent("frames.json") }

    init() {
        // Launched with -clearLibrary (from the Mac, after the frames are copied off): start an empty roll.
        if ProcessInfo.processInfo.arguments.contains("-clearLibrary") { clearAll() }
        load()
    }

    /// Deletes every frame file and the index. Prototype only, and only from a launch argument, never a button.
    private func clearAll() {
        let files = (try? FileManager.default.contentsOfDirectory(at: Storage.frames, includingPropertiesForKeys: nil)) ?? []
        for url in files { try? FileManager.default.removeItem(at: url) }
    }

    var nextNumber: Int { (frames.map(\.number).max() ?? 0) + 1 }

    func add(_ frame: ShotFrame) {
        frames.insert(frame, at: 0)
        save()
    }

    /// The prototype can delete test shots to save space. Flicker itself never deletes.
    func delete(_ frame: ShotFrame) {
        for url in [frame.rawURL, frame.processedURL].compactMap({ $0 }) { try? FileManager.default.removeItem(at: url) }
        frames.removeAll { $0.id == frame.id }
        save()
    }

    func update(_ frame: ShotFrame) {
        guard let i = frames.firstIndex(where: { $0.id == frame.id }) else { return }
        frames[i] = frame
        save()
    }

    private func load() {
        guard let data = try? Data(contentsOf: index),
              let list = try? JSONDecoder().decode([ShotFrame].self, from: data) else { return }
        frames = list.sorted { $0.capturedAt > $1.capturedAt }
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(frames) else { return }
        _ = Storage.write(data, name: "frames.json")
    }
}
