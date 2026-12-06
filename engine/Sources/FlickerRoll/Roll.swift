import Foundation

/// One exposure. Files are paths inside the app's private storage. The RAW is kept only until the
/// roll develops (people never get their originals); the developed photo is the photo.
public struct Frame: Codable, Sendable, Identifiable, Equatable {
    public let id: UUID
    public let number: Int                 // 1…capacity, printed like a frame number on a contact sheet
    public let capturedAt: Date
    public var rawFile: String?
    public var processedFile: String?      // Apple's processed safety copy
    public var developedFile: String?
    public var developedWith: Int?         // stock version used, so a fix can re-develop cleanly
    public var exposureBias: Double?       // the capture's bias (the headroom), undone in the develop

    public init(id: UUID = UUID(), number: Int, capturedAt: Date, rawFile: String?, processedFile: String?,
                exposureBias: Double? = nil) {
        self.id = id
        self.number = number
        self.capturedAt = capturedAt
        self.rawFile = rawFile
        self.processedFile = processedFile
        self.exposureBias = exposureBias
    }
}

/// A roll of film. One stock per roll, fixed when it's loaded. It develops at the next Lab Day.
public struct Roll: Codable, Sendable, Identifiable, Equatable {
    public enum Source: String, Codable, Sendable { case weekly, extra }

    public enum Status: Equatable, Sendable {
        case shooting(left: Int)           // frames left to take
        case full                          // all frames taken, waiting for Lab Day
        case developing                    // Lab Day passed, frames still developing in the background
        case ready                         // every frame developed; reveal can open
    }

    public enum ExposureError: Error, Equatable {
        case rollFull
        case rollAtLab                     // Lab Day has passed; this roll is at the lab
    }

    public let id: UUID
    public private(set) var stockID: String
    public private(set) var stockVersion: Int
    public let source: Source
    public let capacity: Int
    public let loadedAt: Date
    public let developsAt: Date
    public private(set) var frames: [Frame]
    public var revealedAt: Date?

    public init(id: UUID = UUID(), stockID: String, stockVersion: Int, source: Source,
                capacity: Int = 12, loadedAt: Date, clock: LabClock) {
        self.id = id
        self.stockID = stockID
        self.stockVersion = stockVersion
        self.source = source
        self.capacity = capacity
        self.loadedAt = loadedAt
        self.developsAt = clock.developDate(forRollLoadedAt: loadedAt)
        self.frames = []
    }

    public var framesLeft: Int { max(capacity - frames.count, 0) }

    public func status(at now: Date) -> Status {
        if now >= developsAt {
            let allDeveloped = !frames.isEmpty && frames.allSatisfy { $0.developedFile != nil }
            return allDeveloped || frames.isEmpty ? .ready : .developing
        }
        return frames.count >= capacity ? .full : .shooting(left: framesLeft)
    }

    /// Takes a picture. Unused frames don't carry over: once Lab Day passes, the roll is at the lab.
    @discardableResult
    public mutating func expose(at date: Date, rawFile: String?, processedFile: String?, exposureBias: Double? = nil,
                                id: UUID = UUID()) throws -> Frame {
        guard date < developsAt else { throw ExposureError.rollAtLab }
        guard frames.count < capacity else { throw ExposureError.rollFull }
        let frame = Frame(id: id, number: frames.count + 1, capturedAt: date, rawFile: rawFile, processedFile: processedFile,
                          exposureBias: exposureBias)
        frames.append(frame)
        return frame
    }

    /// Changes the film. Allowed only until the first frame (Noah, Dec 3: "You can swap between them when you begin
    /// shooting"): after that the roll keeps its film until it develops.
    @discardableResult
    public mutating func changeFilm(to stockID: String, version: Int) -> Bool {
        guard frames.isEmpty else { return false }
        self.stockID = stockID
        self.stockVersion = version
        return true
    }

    /// Records a developed frame (called by background development, before the reveal).
    public mutating func markDeveloped(_ frameID: UUID, file: String, stockVersion: Int) {
        guard let i = frames.firstIndex(where: { $0.id == frameID }) else { return }
        frames[i].developedFile = file
        frames[i].developedWith = stockVersion
    }

    /// Forgets a frame's RAW and Apple's processed copy once they're deleted: the developed photo is the photo, and
    /// originals are never given out (docs/03).
    public mutating func clearOriginals(_ frameID: UUID) {
        guard let i = frames.firstIndex(where: { $0.id == frameID }) else { return }
        frames[i].rawFile = nil
        frames[i].processedFile = nil
    }
}

/// Everything a person has shot, and the rules for loading new film.
public struct Shelf: Codable, Sendable, Equatable {
    public private(set) var rolls: [Roll] = []

    /// Free rolls each Lab Day week: two rolls of 12, each with its own film (Noah, Dec 5: "let's give them a pair of 12").
    public static let weeklyRolls = 2

    public init() {}

    /// The roll in the camera right now, if any.
    public func current(at now: Date) -> Roll? {
        rolls.last { if case .shooting = $0.status(at: now) { return true } else { return false } }
    }

    /// Free rolls loaded in the Lab Day week that `now` falls in.
    public func weeklyRollsLoaded(at now: Date, clock: LabClock) -> Int {
        let week = clock.week(containing: now)
        return rolls.filter { $0.source == .weekly && week.contains($0.loadedAt) }.count
    }

    /// Two free rolls per Lab Day week.
    public func canLoadWeeklyRoll(at now: Date, clock: LabClock) -> Bool {
        weeklyRollsLoaded(at: now, clock: clock) < Self.weeklyRolls
    }

    /// The rolls of the week `now` falls in, oldest first: what the camera and the library's "this week" show.
    public func thisWeek(at now: Date, clock: LabClock) -> [Roll] {
        let week = clock.week(containing: now)
        return rolls.filter { week.contains($0.loadedAt) }
    }

    /// Loads film. Two weekly rolls are free each week; an extra roll is a purchase and can be loaded any time the
    /// camera is empty. Either way there's only one roll in the camera at once: the second roll's film is chosen
    /// once the first is used.
    @discardableResult
    public mutating func load(stockID: String, stockVersion: Int, source: Roll.Source, at now: Date, clock: LabClock) -> Roll? {
        guard current(at: now) == nil else { return nil }
        if source == .weekly && !canLoadWeeklyRoll(at: now, clock: clock) { return nil }
        let roll = Roll(stockID: stockID, stockVersion: stockVersion, source: source, loadedAt: now, clock: clock)
        rolls.append(roll)
        return roll
    }

    public mutating func update(_ roll: Roll) {
        guard let i = rolls.firstIndex(where: { $0.id == roll.id }) else { return }
        rolls[i] = roll
    }

    /// Rolls whose Lab Day has come, newest first: what Monday's reveal shows.
    public func arrived(at now: Date) -> [Roll] {
        rolls.filter { now >= $0.developsAt }.sorted { $0.developsAt > $1.developsAt }
    }
}
