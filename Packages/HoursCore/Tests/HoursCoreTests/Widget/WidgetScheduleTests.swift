import Foundation
import HoursCore
import Testing

@Suite("What a widget shows without a new reading")
struct WidgetScheduleTests {
    private let clock = DayClock(timeZone: .current)

    private func time(on day: Day, _ hour: Int, _ minute: Int = 0) -> Date {
        clock.start(of: day) + Double(at(hour, minute) * 60)
    }

    /// Returns a schedule and the reading that covers its days.
    private func schedule(readAt time: Date, _ content: ChangingStore.Content = .init())
        -> (schedule: WidgetSchedule, reading: Reading)
    {
        let store = ChangingStore()
        store.content = content
        let schedule = WidgetSchedule(readingAt: time, clock: clock)
        let snapshot = Snapshot(of: [schedule.days], clock: clock, at: time, in: store)
        var settings = SettingsDocument()
        settings.assign(.work, to: ChangingStore.Content.office.description, at: .now)
        settings.select(EventTitle("Commute"), in: .commute, isSelected: true, at: .now)
        return (schedule, Reading(snapshot, settings: settings))
    }

    /// Returns the entry that the system shows at a time.
    private func shown(
        by schedule: WidgetSchedule,
        at time: Date,
    ) throws -> WidgetSchedule.Entry {
        try #require(schedule.entries.last { $0.date <= time })
    }

    @Test
    func `[SR-d8ac060163a0/AK-pc0r] on a Monday it shows the hours of the new week`() throws {
        var content = ChangingStore.Content()
        content.add("Project", on: .friday, at(9)..<at(17))
        content.add("Project", on: Day(18, in: .january2027), at(6)..<at(7))
        let (schedule, reading) = schedule(readAt: time(on: .sunday, 20), content)
        let evaluation = try #require(reading.evaluation)
        let before = try #require(try shown(by: schedule, at: time(on: .sunday, 21)).week)
        #expect(evaluation.summary(of: before)?.actual == .hours(8))
        let monday = time(on: Day(18, in: .january2027), 8)
        let after = try #require(try shown(by: schedule, at: monday).week)
        #expect(after.days == Day(18, in: .january2027)...Day(24, in: .january2027))
        #expect(evaluation.summary(of: after)?.actual == .hours(1))
    }

    @Test
    func `[SR-d8ac060163a0/AK-v0y3] in February it shows no attendance of January`() throws {
        var content = ChangingStore.Content()
        content.add("Commute", on: .friday, at(7)..<at(8))
        content.add("Project", on: .friday, at(9)..<at(17))
        let lastOfJanuary = Day(31, in: .january2027)
        let (schedule, reading) = schedule(readAt: time(on: lastOfJanuary, 20), content)
        let evaluation = try #require(reading.evaluation)
        let before = try #require(try shown(by: schedule, at: time(on: lastOfJanuary, 21)).month)
        #expect(evaluation.summary(of: before)?.attendance != nil)
        let firstOfFebruary = Day(1, in: .february2027)
        let after = try #require(try shown(by: schedule, at: time(on: firstOfFebruary, 8)).month)
        #expect(after == Period(.month, containing: firstOfFebruary))
        #expect(evaluation.summary(of: after) != nil)
        #expect(evaluation.summary(of: after)?.attendance == nil)
    }

    @Test
    func `[SR-cb242e3203aa/AK-gmn7] at 17:05 the figures are old and tell 14:20`() throws {
        let (schedule, reading) = schedule(readAt: time(on: .wednesday, 14, 20))
        #expect(try shown(by: schedule, at: time(on: .wednesday, 17, 5)).isOld)
        #expect(reading.snapshot.time == time(on: .wednesday, 14, 20))
    }

    @Test
    func `[SR-cb242e3203aa/AK-k549] for two hours the figures are not old`() throws {
        let schedule = WidgetSchedule(readingAt: time(on: .wednesday, 14, 20), clock: clock)
        #expect(try !shown(by: schedule, at: time(on: .wednesday, 15, 5)).isOld)
        #expect(try !shown(by: schedule, at: time(on: .wednesday, 16, 19)).isOld)
    }

    @Test
    func `an entry follows for the age, the next day, each new week and month, and the end`() {
        let time = time(on: .wednesday, 14, 20)
        let schedule = WidgetSchedule(readingAt: time, clock: clock)
        let starts = [
            .thursday, Day(18, in: .january2027), Day(25, in: .january2027),
            Day(1, in: .february2027), Day(8, in: .february2027), Day(15, in: .february2027),
            Day(22, in: .february2027), Day(1, in: .march2027),
        ]
        #expect(schedule.days == .newYear...Day(28, in: .february2027))
        #expect(schedule.entries.map(\.date) == [time, time + 7_200] + starts.map(clock.start))
        #expect(schedule.nextReading == time + 1_800)
    }

    @Test
    func `a time that starts a day, a week and a month at once is one entry`() {
        let time = clock.start(of: Day(1, in: .february2027)) - 7_200
        let entries = WidgetSchedule(readingAt: time, clock: clock).entries
        #expect(entries.prefix(3).map(\.date) == [time, time + 7_200, time + 7_200 + 7 * 86_400])
        #expect(entries.map(\.isOld).firstIndex(of: true) == 1)
    }

    @Test
    func `after the last day that was read there is no figure`() throws {
        let time = time(on: Day(10, in: .march2027), 14, 20)
        let (schedule, reading) = schedule(readAt: time)
        let evaluation = try #require(reading.evaluation)
        let firstOfMay = Day(1, in: .may2027)
        let saturday = try shown(by: schedule, at: clock.start(of: firstOfMay))
        #expect(saturday.week == Period(.week, containing: firstOfMay))
        #expect(saturday.month == nil)
        #expect(evaluation.summary(of: Period(.month, containing: firstOfMay)) == nil)
        let last = try #require(schedule.entries.last)
        #expect(last.date == clock.start(of: Day(3, in: .may2027)))
        #expect(last.week == nil)
        #expect(last.month == nil)
        #expect(last.isOld)
    }

    @Test
    func `on every later day it shows the week and the month of that day, if they were read`()
        throws
    {
        for start in stride(from: Day.newYear, to: Day.newYear.advanced(by: 1_461), by: 11) {
            let schedule = WidgetSchedule(readingAt: clock.start(of: start) + 43_200, clock: clock)
            let covered = schedule.days
            #expect(covered.count <= 77)
            for day in start...covered.upperBound.advanced(by: 40) {
                let entry = try shown(by: schedule, at: clock.start(of: day) + 43_200)
                for (unit, period) in [(Period.Unit.week, entry.week), (.month, entry.month)] {
                    let current = Period(unit, containing: day)
                    let isRead =
                        covered.contains(current.days.lowerBound)
                        && covered.contains(current.days.upperBound)
                    #expect(period == (isRead ? current : nil))
                }
            }
        }
    }
}
