import Foundation

/// The weekly clock: every Monday your photos arrive, your new roll loads, and the winners are announced.
///
/// - Lab Day is Monday at 8 am in the person's own time zone. Every roll loaded during a week
///   develops at the next Lab Day, whether it's the weekly roll or one more roll bought on Saturday.
/// - Submissions for a revealed roll close that Thursday at 11:59:59 pm in one fixed time zone
///   (New York), so the competition has a single deadline. Each person sees it in their local time.
/// - All date maths goes through `Calendar`, so daylight-saving changes keep Lab Day at 8 am local.
///
/// The local clock can be moved forward by hand to develop early. For v1 that's accepted; paid
/// features and competition deadlines will check server time later.
public struct LabClock: Sendable {
    public var calendar: Calendar
    public var labWeekday: Int
    public var labHour: Int
    public var submissionTimeZone: TimeZone
    public var submissionCloseWeekday: Int

    public init(timeZone: TimeZone = .current,
                labWeekday: Int = 2,            // Gregorian: 1 = Sunday, 2 = Monday
                labHour: Int = 8,
                submissionTimeZone: TimeZone = TimeZone(identifier: "America/New_York")!,
                submissionCloseWeekday: Int = 5) { // Thursday
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = timeZone
        self.calendar = cal
        self.labWeekday = labWeekday
        self.labHour = labHour
        self.submissionTimeZone = submissionTimeZone
        self.submissionCloseWeekday = submissionCloseWeekday
    }

    var labMoment: DateComponents { DateComponents(hour: labHour, minute: 0, second: 0, weekday: labWeekday) }

    /// The first Lab Day strictly after `date`.
    public func nextLabDay(after date: Date) -> Date {
        calendar.nextDate(after: date, matching: labMoment, matchingPolicy: .nextTime, repeatedTimePolicy: .first, direction: .forward)!
    }

    /// The most recent Lab Day at or before `date`.
    public func labDay(atOrBefore date: Date) -> Date {
        calendar.nextDate(after: date.addingTimeInterval(1), matching: labMoment, matchingPolicy: .nextTime, repeatedTimePolicy: .first, direction: .backward)!
    }

    /// The roll week that `date` falls in: from one Lab Day up to (not including) the next.
    public func week(containing date: Date) -> DateInterval {
        let start = labDay(atOrBefore: date)
        return DateInterval(start: start, end: nextLabDay(after: start))
    }

    /// When a roll loaded at `date` develops.
    public func developDate(forRollLoadedAt date: Date) -> Date {
        nextLabDay(after: date)
    }

    /// When submissions close for the roll revealed on `labDay`.
    public func submissionDeadline(forRevealOn labDay: Date) -> Date {
        var ny = Calendar(identifier: .gregorian)
        ny.timeZone = submissionTimeZone
        let close = DateComponents(hour: 23, minute: 59, second: 59, weekday: submissionCloseWeekday)
        return ny.nextDate(after: labDay, matching: close, matchingPolicy: .nextTime, repeatedTimePolicy: .first, direction: .forward)!
    }

    /// When the winners for a reveal are announced: the following Lab Day.
    public func winnersAnnounced(forRevealOn labDay: Date) -> Date {
        nextLabDay(after: labDay)
    }

    /// Whether the submission window for this week's reveal is open at `date`.
    public func submissionsOpen(at date: Date) -> Bool {
        let reveal = labDay(atOrBefore: date)
        return date >= reveal && date <= submissionDeadline(forRevealOn: reveal)
    }
}
