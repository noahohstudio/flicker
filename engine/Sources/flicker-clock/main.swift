import Foundation
import FlickerRoll

// flicker-clock: checks the Monday Lab Day clock and the roll rules.
//   swift run flicker-clock            runs every check
//   swift run flicker-clock --now      shows this week's schedule in your time zone

var failures = 0
func check(_ ok: Bool, _ what: String) {
    print((ok ? "  pass  " : "  FAIL  ") + what)
    if !ok { failures += 1 }
}

func date(_ s: String, _ tz: String) -> Date {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US_POSIX")
    f.timeZone = TimeZone(identifier: tz)!
    f.dateFormat = "yyyy-MM-dd HH:mm:ss"
    return f.date(from: s)!
}

func show(_ d: Date, _ tz: String) -> String {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US_POSIX")
    f.timeZone = TimeZone(identifier: tz)!
    f.dateFormat = "EEE d MMM yyyy, HH:mm:ss zzz"
    return f.string(from: d)
}

if CommandLine.arguments.contains("--now") {
    let clock = LabClock()
    let now = Date()
    let tz = TimeZone.current.identifier
    let next = clock.nextLabDay(after: now)
    let last = clock.labDay(atOrBefore: now)
    print("Now:                  \(show(now, tz))")
    print("Next Lab Day:         \(show(next, tz))")
    print("Submissions close:    \(show(clock.submissionDeadline(forRevealOn: last), tz)) (for the roll revealed \(show(last, tz)))")
    print("Submissions open now: \(clock.submissionsOpen(at: now) ? "yes" : "no")")
    exit(0)
}

let ny = "America/New_York", seoul = "Asia/Seoul", london = "Europe/London"
let nyClock = LabClock(timeZone: TimeZone(identifier: ny)!)

print("Lab Day")
check(nyClock.nextLabDay(after: date("2026-12-01 18:00:00", ny)) == date("2026-12-07 08:00:00", ny),
      "Tue 1 Dec evening → develops Mon 7 Dec, 8 am")
check(nyClock.nextLabDay(after: date("2026-12-06 23:30:00", ny)) == date("2026-12-07 08:00:00", ny),
      "Sun 11:30 pm → develops 8.5 hours later, Mon 8 am")
check(nyClock.nextLabDay(after: date("2026-12-07 07:59:59", ny)) == date("2026-12-07 08:00:00", ny),
      "Mon 7:59:59 am → still this Monday")
check(nyClock.nextLabDay(after: date("2026-12-07 08:00:00", ny)) == date("2026-12-14 08:00:00", ny),
      "Mon 8:00 am exactly → next Monday")
check(nyClock.labDay(atOrBefore: date("2026-12-07 08:00:00", ny)) == date("2026-12-07 08:00:00", ny),
      "Lab Day itself is the start of its week")
check(nyClock.week(containing: date("2026-12-03 12:00:00", ny)).duration == 7 * 24 * 3600,
      "an ordinary week is exactly 7 days")

print("Daylight saving (US clocks go forward Sun 14 Mar 2027, back Sun 7 Nov 2027)")
let spring = nyClock.nextLabDay(after: date("2027-03-13 12:00:00", ny))
check(spring == date("2027-03-15 08:00:00", ny), "week across spring forward still develops at 8 am local")
check(nyClock.week(containing: date("2027-03-10 12:00:00", ny)).duration == 7 * 24 * 3600 - 3600,
      "that week is one hour shorter, and that's fine")
let fall = nyClock.nextLabDay(after: date("2027-11-06 12:00:00", ny))
check(fall == date("2027-11-08 08:00:00", ny), "week across fall back still develops at 8 am local")

print("Time zones (one competition deadline, Thursday 11:59 pm New York)")
let reveal = date("2026-12-07 08:00:00", ny)
let deadline = nyClock.submissionDeadline(forRevealOn: reveal)
check(deadline == date("2026-12-10 23:59:59", ny), "reveal Mon 7 Dec → submissions close Thu 10 Dec, 11:59 pm ET")
let seoulClock = LabClock(timeZone: TimeZone(identifier: seoul)!)
let seoulReveal = seoulClock.nextLabDay(after: date("2026-12-01 18:00:00", seoul))
check(seoulReveal == date("2026-12-07 08:00:00", seoul), "Seoul: Lab Day is 8 am Seoul time")
check(seoulClock.submissionDeadline(forRevealOn: seoulReveal) == deadline,
      "Seoul sees the same deadline: \(show(deadline, seoul))")
let londonClock = LabClock(timeZone: TimeZone(identifier: london)!)
check(londonClock.submissionDeadline(forRevealOn: londonClock.nextLabDay(after: date("2026-12-01 18:00:00", london))) == deadline,
      "London sees the same deadline: \(show(deadline, london))")
check(nyClock.submissionsOpen(at: date("2026-12-09 10:00:00", ny)), "open on Wednesday")
check(!nyClock.submissionsOpen(at: date("2026-12-11 09:00:00", ny)), "closed on Friday")
check(nyClock.winnersAnnounced(forRevealOn: reveal) == date("2026-12-14 08:00:00", ny), "winners announced the next Monday")

print("Rolls")
var shelf = Shelf()
let tue = date("2026-12-01 18:00:00", ny)
let roll = shelf.load(stockID: "day", stockVersion: 2, source: .weekly, at: tue, clock: nyClock)
check(roll != nil && roll!.developsAt == date("2026-12-07 08:00:00", ny), "first roll loads straight away and develops Monday")
check(shelf.load(stockID: "mono", stockVersion: 2, source: .extra, at: tue, clock: nyClock) == nil, "only one roll in the camera at a time")
var r = roll!
for n in 0..<12 { _ = try? r.expose(at: tue.addingTimeInterval(Double(n) * 3600), rawFile: "raw\(n).dng", processedFile: nil) }
check(r.frames.count == 12 && r.frames.last?.number == 12, "12 exposures, numbered 1–12")
check((try? r.expose(at: tue.addingTimeInterval(13 * 3600), rawFile: nil, processedFile: nil)) == nil, "a 13th exposure is refused")
check(r.status(at: date("2026-12-05 20:00:00", ny)) == .full, "full on Saturday night: waiting for Lab Day")
shelf.update(r)
check(shelf.canLoadWeeklyRoll(at: date("2026-12-05 20:00:00", ny), clock: nyClock), "a second free roll this week")
var second = shelf.load(stockID: "mono", stockVersion: 2, source: .weekly, at: date("2026-12-05 19:00:00", ny), clock: nyClock)!
check(second.changeFilm(to: "digi", version: 2) && second.stockID == "digi", "the film changes until the first frame")
_ = try? second.expose(at: date("2026-12-05 19:30:00", ny), rawFile: "s1.dng", processedFile: nil)
check(!second.changeFilm(to: "day", version: 2) && second.stockID == "digi", "then it stays")
for n in 1..<12 { _ = try? second.expose(at: date("2026-12-05 19:30:00", ny).addingTimeInterval(Double(n) * 60), rawFile: "s\(n).dng", processedFile: nil) }
shelf.update(second)
check(shelf.thisWeek(at: date("2026-12-05 20:00:00", ny), clock: nyClock).count == 2, "this week: two rolls")
check(!shelf.canLoadWeeklyRoll(at: date("2026-12-05 20:00:00", ny), clock: nyClock), "no third free roll this week")
let extra = shelf.load(stockID: "digi", stockVersion: 2, source: .extra, at: date("2026-12-05 20:00:00", ny), clock: nyClock)
check(extra?.developsAt == date("2026-12-07 08:00:00", ny), "one more roll on Saturday develops the same Monday")
check(r.status(at: date("2026-12-07 08:00:01", ny)) == .developing, "Monday: frames still developing")
for f in r.frames { r.markDeveloped(f.id, file: "dev\(f.number).heic", stockVersion: 2) }
check(r.status(at: date("2026-12-07 08:00:01", ny)) == .ready, "Monday: all developed, reveal can open")
var partial = Roll(stockID: "mono", stockVersion: 2, source: .weekly, loadedAt: date("2026-12-07 09:00:00", ny), clock: nyClock)
_ = try? partial.expose(at: date("2026-12-08 12:00:00", ny), rawFile: "a.dng", processedFile: nil)
check((try? partial.expose(at: date("2026-12-14 08:00:01", ny), rawFile: nil, processedFile: nil)) == nil,
      "unused frames don't carry over once the roll is at the lab")
check(shelf.canLoadWeeklyRoll(at: date("2026-12-07 08:00:01", ny), clock: nyClock), "a new free roll on Monday")

print(failures == 0 ? "\nAll checks passed." : "\n\(failures) check(s) failed.")
exit(failures == 0 ? 0 : 1)
