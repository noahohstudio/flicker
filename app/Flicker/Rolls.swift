import CoreLocation
import FlickerDevelop
import FlickerRoll
import Foundation
import SwiftUI

/// Where Flecker keeps things: inside the app, in Application Support, which the person's own iCloud backup
/// includes. Nothing goes to a server of ours (Noah, December 6, on where photos live: "Yes, as proposed").
enum Files {
    static let root: URL = make(URL.applicationSupportDirectory.appending(path: "Flecker", directoryHint: .isDirectory))
    /// Frames waiting for Monday: the Bayer RAW and Apple's processed copy. Deleted once the frame develops.
    static let frames: URL = make(root.appending(path: "Frames", directoryHint: .isDirectory))
    /// Developed photos, the only copy we keep.
    static let photos: URL = make(root.appending(path: "Photos", directoryHint: .isDirectory))
    static let state = root.appending(path: "state.json")

    private static func make(_ url: URL) -> URL {
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    static func frame(_ name: String?) -> URL? { name.map { frames.appending(path: $0) } }
    static func photo(_ name: String?) -> URL? { name.map { photos.appending(path: $0) } }

    /// Writes in one step (a temporary file, then a rename), so a crash never leaves half a file.
    @discardableResult
    static func write(_ data: Data, to url: URL) -> Bool {
        do { try data.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication]); return true }
        catch { return false }
    }

    static func delete(_ url: URL?) { if let url { try? FileManager.default.removeItem(at: url) } }
}

/// The three films, in their order (Noah, December 3). Engine ids keep the old names: Blush is "day", Color is "digi".
struct Film: Identifiable, Equatable {
    let id: String
    let name: String
    let line: String
    static let all: [Film] = Stock.all.map { Film(id: $0.id, name: $0.name, line: Film.lines[$0.id] ?? "") }
    static func named(_ id: String) -> Film { all.first { $0.id == id } ?? all[0] }
    /// The line under each film on the film sheet, from the camera prototype.
    static let lines: [String: String] = [
        "day": "Warm, glowing highlights",
        "mono": "Black and white, soft grain",
        "digi": "Punchy and crisp, little grain",
    ]
}

/// Everything a person has shot, and the week's rules: two rolls of 12, each with its own film, one in the camera at
/// a time, developing on Monday at 8 am.
@MainActor
final class Rolls: ObservableObject {
    static let shared = Rolls()

    private struct State: Codable {
        var shelf = Shelf()
        /// Frames already saved to Photos, so a photo is never saved twice.
        var saved: Set<UUID> = []
        /// What a person adds to a frame: its name, its turn, where it was taken, whether it's deleted.
        var notes: [UUID: Note] = [:]
        /// The Lab Day that opened the week whose section has opened in the library (SPEC 5.4), so it plays once a week.
        var weekSeen: Date?

        init() {}
        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            shelf = try c.decodeIfPresent(Shelf.self, forKey: .shelf) ?? Shelf()
            saved = try c.decodeIfPresent(Set<UUID>.self, forKey: .saved) ?? []
            notes = try c.decodeIfPresent([UUID: Note].self, forKey: .notes) ?? [:]
            weekSeen = try c.decodeIfPresent(Date.self, forKey: .weekSeen)
        }
    }

    struct Note: Codable, Equatable {
        var name: String?
        /// Quarter turns clockwise, 0 to 3 (Photo v8's Turn).
        var turn = 0
        var latitude: Double?
        var longitude: Double?
        var place: String?
        /// Taken out of Flecker (Noah, December 6: "Delete from Flecker only"). The copy in Photos stays.
        var deleted = false
    }

    @Published private var state = State()
    /// Moves every minute, so countdowns and Monday arriving show without a tap.
    @Published private(set) var now = Date()
    let clock = LabClock()
    private var timer: Timer?

    init() {
        if let data = try? Data(contentsOf: Files.state), let saved = try? JSONDecoder().decode(State.self, from: data) {
            state = saved
        }
        #if INTERNAL
        offset = UserDefaults.standard.double(forKey: "internal.clockOffset")
        #endif
        refresh()
        timer = Timer.scheduledTimer(withTimeInterval: 20, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.refresh() }
        }
    }

    func refresh() { now = Date().addingTimeInterval(offset) }

    private func save() {
        guard let data = try? JSONEncoder().encode(state) else { return }
        Files.write(data, to: Files.state)
    }

    // MARK: The week

    var shelf: Shelf { state.shelf }

    /// The roll in the camera, if a film has been chosen and it isn't used up.
    var current: Roll? { state.shelf.current(at: now) }

    /// This week's rolls, oldest first.
    var thisWeek: [Roll] { state.shelf.thisWeek(at: now, clock: clock) }

    /// Free rolls not yet loaded this week.
    var freeRollsLeft: Int { Shelf.weeklyRolls - state.shelf.weeklyRollsLoaded(at: now, clock: clock) }

    enum CameraState: Equatable {
        /// No film in the camera yet; `roll` is which of the week's rolls it will be (1 or 2).
        case chooseFilm(roll: Int)
        case shooting(Roll)
        case outOfFilm
    }

    var camera: CameraState {
        if let roll = current { return .shooting(roll) }
        if freeRollsLeft > 0 { return .chooseFilm(roll: Shelf.weeklyRolls - freeRollsLeft + 1) }
        return .outOfFilm
    }

    /// Frames left this week across the rolls still to shoot: the roll in the camera plus any free roll not loaded.
    var framesLeftThisWeek: Int { (current?.framesLeft ?? 0) + freeRollsLeft * 12 }

    /// When this week's rolls develop.
    var nextLabDay: Date { clock.nextLabDay(after: now) }

    /// The week's free rolls in order, with whether each is used up: the counter's dots (Two rolls v1 · B).
    var dots: [Bool] {
        if camera == .outOfFilm { return Array(repeating: true, count: max(Shelf.weeklyRolls, weekly.count)) }
        let rolls = weekly
        return (0..<max(Shelf.weeklyRolls, rolls.count)).map { i in i < rolls.count && rolls[i].framesLeft == 0 }
    }

    /// Rolls still to come this week after the one you're on.
    var rollsAfter: Int {
        current != nil ? freeRollsLeft : max(0, freeRollsLeft - 1)
    }

    private var weekly: [Roll] { thisWeek.filter { $0.source == .weekly } }

    /// The film of the last roll that was used this week, for Out of film.
    var lastFilm: Film? { thisWeek.last.map { Film.named($0.stockID) } }

    /// Frames taken this week, across every roll.
    var takenThisWeek: Int { thisWeek.reduce(0) { $0 + $1.frames.count } }

    /// Chooses the film: loads the next free roll, or changes the film if no frame is on the roll yet.
    func choose(_ film: Film) {
        let version = Stock.all.first { $0.id == film.id }?.version ?? 1
        if var roll = current {
            guard roll.changeFilm(to: film.id, version: version) else { return }
            state.shelf.update(roll)
        } else {
            state.shelf.load(stockID: film.id, stockVersion: version, source: .weekly, at: now, clock: clock)
        }
        save()
    }

    /// Records a frame the camera has written.
    func expose(_ shot: Shot) {
        guard var roll = current else {
            InternalLog.note("rolls: a frame arrived with no roll in the camera")
            Files.delete(Files.frame(shot.rawFile)); Files.delete(Files.frame(shot.processedFile))
            return
        }
        let taken = Date().addingTimeInterval(offset)
        do {
            try roll.expose(at: taken, rawFile: shot.rawFile, processedFile: shot.processedFile,
                            exposureBias: Double(shot.exposureBias), id: shot.id)
        } catch {
            // The roll went to the lab (Monday came) or was full: the frame can't join it.
            InternalLog.note("rolls: the frame couldn't join the roll, \(error)")
            Files.delete(Files.frame(shot.rawFile)); Files.delete(Files.frame(shot.processedFile))
            return
        }
        if let place = shot.location {
            state.notes[shot.id, default: Note()].latitude = place.coordinate.latitude
            state.notes[shot.id, default: Note()].longitude = place.coordinate.longitude
        }
        state.shelf.update(roll)
        save()
    }

    // MARK: The library

    /// Rolls whose Monday has come and that have frames on them, newest first.
    var arrived: [Roll] {
        state.shelf.arrived(at: now).filter { !$0.frames.isEmpty }
            .sorted { ($0.developsAt, $0.loadedAt) > ($1.developsAt, $1.loadedAt) }
    }

    /// Whether every frame of every roll that has arrived but isn't open yet has developed, so the reveal can play.
    var readyToReveal: Bool {
        !pending.isEmpty && pending.allSatisfy { $0.frames.allSatisfy { $0.developedFile != nil } }
    }

    /// Frames whose Monday has come but haven't developed yet.
    var waitingToDevelop: [(roll: Roll, frame: FlickerRoll.Frame)] {
        state.shelf.arrived(at: now).flatMap { roll in
            roll.frames.filter { $0.developedFile == nil }.map { (roll, $0) }
        }
    }

    /// Every frame not developed yet, oldest first, whatever its Monday: what overnight developing works through. The
    /// photos stay hidden until their roll arrives on Monday.
    var undeveloped: [(roll: Roll, frame: FlickerRoll.Frame)] {
        state.shelf.rolls.flatMap { roll in roll.frames.filter { $0.developedFile == nil }.map { (roll, $0) } }
    }

    func developed(roll rollID: UUID, frame frameID: UUID, file: String, stockVersion: Int) {
        guard var roll = state.shelf.rolls.first(where: { $0.id == rollID }),
              let frame = roll.frames.first(where: { $0.id == frameID }) else { return }
        roll.markDeveloped(frameID, file: file, stockVersion: stockVersion)
        Files.delete(Files.frame(frame.rawFile))
        Files.delete(Files.frame(frame.processedFile))
        roll.clearOriginals(frameID)
        state.shelf.update(roll)
        save()
        // A photo that develops after its roll was opened still goes to Photos.
        if roll.revealedAt != nil, Prefs.savesToPhotos, !state.saved.contains(frameID) {
            Darkroom.shared.saveToPhotos([toSave(frame, file: file)]) { saved in if !saved.isEmpty { self.markSaved(frameID) } }
        }
    }

    func revealed(_ rollID: UUID) {
        guard var roll = state.shelf.rolls.first(where: { $0.id == rollID }), roll.revealedAt == nil else { return }
        roll.revealedAt = now
        state.shelf.update(roll)
        save()
    }

    /// Opens a roll that has arrived: marks it revealed and saves every photo on it to Photos, which Noah chose on
    /// December 3 ("Photo: v3 · B, Saved automatically": "this is better"). Photos asks for add-only access the first
    /// time; a photo already saved is never saved again.
    func reveal(_ roll: Roll) {
        revealed(roll.id)
        guard Prefs.savesToPhotos else { return }
        let photos = roll.frames.filter { !state.saved.contains($0.id) && !note($0.id).deleted }
            .compactMap { f in f.developedFile.map { toSave(f, file: $0) } }
        guard !photos.isEmpty else { return }
        Darkroom.shared.saveToPhotos(photos) { saved in
            for frame in roll.frames where frame.developedFile.map(saved.contains) == true { self.markSaved(frame.id) }
        }
    }

    func isSaved(_ frameID: UUID) -> Bool { state.saved.contains(frameID) }

    private func toSave(_ frame: FlickerRoll.Frame, file: String) -> Darkroom.ToSave {
        let n = note(frame.id)
        let place = n.latitude.flatMap { lat in n.longitude.map { CLLocation(latitude: lat, longitude: $0) } }
        return Darkroom.ToSave(file: file, taken: frame.capturedAt, location: place)
    }

    // MARK: Notes on frames

    func note(_ frameID: UUID) -> Note { state.notes[frameID] ?? Note() }

    func rename(_ frameID: UUID, _ name: String) {
        let trimmed = String(name.prefix(60))
        state.notes[frameID, default: Note()].name = trimmed.isEmpty ? nil : trimmed
        save()
    }

    func turn(_ frameID: UUID) {
        state.notes[frameID, default: Note()].turn = (note(frameID).turn + 1) % 4
        save()
    }

    func setPlace(_ frameID: UUID, _ place: String) {
        state.notes[frameID, default: Note()].place = place
        save()
    }

    /// Takes a frame out of Flecker for good: its developed photo is deleted here. The copy in Photos stays (Noah,
    /// December 6: "Delete from Flecker only"), so Flecker never needs more than add-only access to Photos.
    func delete(_ frame: FlickerRoll.Frame) {
        Files.delete(Files.photo(frame.developedFile))
        state.notes[frame.id, default: Note()].deleted = true
        save()
    }

    /// A roll's frames that are still in Flecker, in the order they were taken.
    func kept(_ roll: Roll) -> [FlickerRoll.Frame] { roll.frames.filter { !note($0.id).deleted } }

    // MARK: The library

    /// Rolls that have arrived and been opened, newest first: the library's past rolls.
    var revealedRolls: [Roll] { arrived.filter { $0.revealedAt != nil && !kept($0).isEmpty } }

    /// Rolls that have arrived but haven't been opened yet, newest first.
    var pending: [Roll] { arrived.filter { $0.revealedAt == nil } }

    /// Whether this week's section has opened in the library yet (it does once a week, after the first frame).
    var weekSectionSeen: Bool { state.weekSeen == clock.labDay(atOrBefore: now) }

    func markWeekSectionSeen() {
        state.weekSeen = clock.labDay(atOrBefore: now)
        save()
    }

    func markSaved(_ frameID: UUID) {
        state.saved.insert(frameID)
        save()
    }

    // MARK: Internal builds only

    /// How far the app's clock is moved on, for seeing Monday without waiting. Internal builds only: the App Store
    /// build has no way to move it, since Apple's 2.5.19 rules out hidden features.
    private(set) var offset: TimeInterval = 0

    #if INTERNAL
    func goToLabDay() {
        offset += nextLabDay.timeIntervalSince(now) + 1
        UserDefaults.standard.set(offset, forKey: "internal.clockOffset")
        refresh()
    }

    func backToNow() {
        offset = 0
        UserDefaults.standard.set(offset, forKey: "internal.clockOffset")
        refresh()
    }

    func startOver() {
        for dir in [Files.frames, Files.photos] {
            for url in (try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil)) ?? [] {
                try? FileManager.default.removeItem(at: url)
            }
        }
        state = State()
        save()
        backToNow()
    }
    #endif
}

/// One press of the shutter, as written to disk.
struct Shot {
    let id: UUID
    let rawFile: String?
    let processedFile: String?
    let exposureBias: Float
    var location: CLLocation?
}
