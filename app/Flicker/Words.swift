import Foundation

/// How Flecker writes dates, counts and countdowns (app/SPEC.md, section 2). Words written out, numbers stay numbers.
enum Words {
    private static let months = ["January", "February", "March", "April", "May", "June", "July", "August",
                                 "September", "October", "November", "December"]
    private static let days = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
    private static var calendar: Calendar { Calendar.current }

    /// A roll's name: the Monday it develops, with no weekday (Noah, December 3: "Just December 7th?").
    static func rollName(_ date: Date) -> String {
        let c = calendar.dateComponents([.month, .day], from: date)
        return "\(months[c.month! - 1]) \(c.day!)\(ordinal(c.day!))"
    }

    static func ordinal(_ n: Int) -> String {
        if (11...13).contains(n % 100) { return "th" }
        switch n % 10 { case 1: return "st"; case 2: return "nd"; case 3: return "rd"; default: return "th" }
    }

    /// "Thursday 26 November"
    static func day(_ date: Date) -> String {
        let c = calendar.dateComponents([.weekday, .month, .day], from: date)
        return "\(days[c.weekday! - 1]) \(c.day!) \(months[c.month! - 1])"
    }

    /// "3:09 pm"
    static func time(_ date: Date) -> String {
        let c = calendar.dateComponents([.hour, .minute], from: date)
        let h = c.hour! % 12 == 0 ? 12 : c.hour! % 12
        return "\(h):" + String(format: "%02d", c.minute!) + (c.hour! < 12 ? " am" : " pm")
    }

    /// "Thursday 26 November, 3:09 pm"
    static func taken(_ date: Date) -> String { "\(day(date)), \(time(date))" }

    /// "November 30th, 8 am"
    static func developed(_ labDay: Date) -> String { "\(rollName(labDay)), 8 am" }

    /// "Develops in 3 days and 23 hours": at most two units, rounded down.
    static func countdown(from now: Date, to then: Date) -> String {
        let total = max(0, Int(then.timeIntervalSince(now)))
        let d = total / 86_400, h = (total % 86_400) / 3_600, m = (total % 3_600) / 60
        func unit(_ n: Int, _ word: String) -> String { "\(n) \(word)\(n == 1 ? "" : "s")" }
        let text: String
        if d > 0 && h > 0 { text = "\(unit(d, "day")) and \(unit(h, "hour"))" }
        else if d > 0 { text = unit(d, "day") }
        else if h > 0 && m > 0 { text = "\(unit(h, "hour")) and \(unit(m, "minute"))" }
        else if h > 0 { text = unit(h, "hour") }
        else if m > 0 { text = unit(m, "minute") }
        else { text = "less than a minute" }
        return "Develops in " + text
    }

    /// The counter's chip: two lines (SPEC 4.4).
    static func chip(framesLeft: Int, rollsAfter: Int, outOfFilm: Bool, rollsThisWeek: Int) -> (String, String) {
        if outOfFilm { return ("No frames left", rollsThisWeek == 2 ? "Both rolls taken" : "All \(rollsThisWeek) rolls taken") }
        let one: String
        switch framesLeft {
        case 12: one = "12 frames on this roll"
        case 1: one = "1 frame left on this roll"
        default: one = "\(framesLeft) frames left on this roll"
        }
        let two = rollsAfter > 0 ? "\(rollsAfter) more roll\(rollsAfter == 1 ? "" : "s") after this" : "Your last roll this week"
        return (one, two)
    }
}
