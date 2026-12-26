import Foundation
import HoursCore
import Testing

@Suite("What a widget shows without a new reading")
struct WidgetScheduleTests {
    private static let commute = DeviceCalendar(
        id: CalendarID("commute"),
        description: CalendarDescription(title: "Commute", account: "Home"),
    )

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
        store.content.calendars.append(Self.commute)
        let schedule = WidgetSchedule(readingAt: time, clock: clock)
        let snapshot = Snapshot(of: [schedule.days], clock: clock, at: time, in: store)
        var settings = SettingsDocument()
        settings.assign(.work, to: ChangingStore.Content.office.description, at: .now)
        settings.assign(.commute, to: Self.commute.description, at: .now)
        return (schedule, Reading(snapshot, settings: settings))
    }

    /// Returns the entry that the system shows at a time.
    private func shown(
        by schedule: WidgetSchedule,
        at time: Date,
    ) throws -> WidgetSchedule.Entry {
        try #require(schedule.entries.last { $0.date <= time })
    }

    /// Returns the period that the system shows at a time.
    private func shown(
        _ unit: Period.Unit,
        by schedule: WidgetSchedule,
        at time: Date,
    ) throws -> Period {
        Period(unit, containing: try #require(try shown(by: schedule, at: time).day))
    }

    @Test
    func `[SR-d8ac060163a0/AK-pc0r] on a Monday it shows the hours of the new week`() throws {
        var content = ChangingStore.Content()
        content.add("Project", on: .friday, at(9)..<at(17))
        content.add("Project", on: Day(18, in: .january2027), at(6)..<at(7))
        let (schedule, reading) = schedule(readAt: time(on: .sunday, 20), content)
        let evaluation = try #require(reading.evaluation)
        let before = try shown(.week, by: schedule, at: time(on: .sunday, 21))
        #expect(evaluation.summary(of: before)?.actual == .hours(8))
        let monday = time(on: Day(18, in: .january2027), 8)
        let after = try shown(.week, by: schedule, at: monday)
        #expect(after.days == Day(18, in: .january2027)...Day(24, in: .january2027))
        #expect(evaluation.summary(of: after)?.actual == .hours(1))
    }

    @Test
    func `[SR-d8ac060163a0/AK-v0y3] in February it shows no attendance of January`() throws {
        var content = ChangingStore.Content()
        content.add("Project", on: .friday, at(9)..<at(17))
        let lastOfJanuary = Day(31, in: .january2027)
        let (schedule, reading) = schedule(readAt: time(on: lastOfJanuary, 20), content)
        let evaluation = try #require(reading.evaluation)
        let before = try shown(.month, by: schedule, at: time(on: lastOfJanuary, 21))
        #expect(evaluation.summary(of: before)?.attendance != nil)
        let firstOfFebruary = Day(1, in: .february2027)
        let after = try shown(.month, by: schedule, at: time(on: firstOfFebruary, 8))
        #expect(after == Period(.month, containing: firstOfFebruary))
        #expect(evaluation.summary(of: after) != nil)
        #expect(evaluation.summary(of: after)?.attendance == nil)
    }

    @Test
    func `[SR-d8ac060163a0/AK-szgy] on New Year's Day it shows the hours of the new year`() throws {
        let january2028 = Month(1, of: 2_028)
        let newYearsEve = january2028.first.advanced(by: -1)
        var content = ChangingStore.Content()
        content.add("Project", on: newYearsEve, at(9)..<at(17))
        content.add("Project", on: Day(3, in: january2028), at(6)..<at(7))
        content.add("Project", on: Day(29, in: Month(12, of: 2_028)), at(6)..<at(8))
        let (schedule, reading) = schedule(readAt: time(on: newYearsEve, 20), content)
        let evaluation = try #require(reading.evaluation)
        let before = try shown(.year, by: schedule, at: time(on: newYearsEve, 21))
        #expect(evaluation.summary(of: before)?.actual == .hours(8))
        let after = try shown(.year, by: schedule, at: time(on: january2028.first, 8))
        #expect(after == Period(.year, containing: january2028.first))
        #expect(evaluation.summary(of: after)?.actual == .hours(3))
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

    @Test(arguments: [
        // Friday, 1 January 2027, lies in a week of the year before.
        (Day.newYear, Day(28, in: .december2026), Day(31, in: Month(12, of: 2_027))),
        (Day.wednesday, .newYear, Day(31, in: Month(12, of: 2_027))),
        // The week of the last day of December ends in January.
        (Day(9, in: Month(11, of: 2_027)), .newYear, Day(2, in: Month(1, of: 2_028))),
        (Day(1, in: Month(12, of: 2_027)), .newYear, Day(31, in: Month(12, of: 2_028))),
    ])
    func `it reads the year, and in December the next one as well`(
        today: Day,
        first: Day,
        last: Day,
    ) {
        let schedule = WidgetSchedule(readingAt: time(on: today, 12), clock: clock)
        #expect(schedule.days == first...last)
    }

    @Test
    func `after the next month there is no figure`() throws {
        let schedule = WidgetSchedule(
            readingAt: time(on: Day(10, in: .march2027), 14, 20),
            clock: clock,
        )
        let lastOfApril = Day(30, in: .april2027)
        #expect(try shown(by: schedule, at: time(on: lastOfApril, 23)).day != nil)
        let last = try #require(schedule.entries.last)
        #expect(last.date == clock.start(of: Day(1, in: .may2027)))
        #expect(last.day == nil && last.isOld)
    }

    @Test
    func `each later day has its week, its month and its year, and all three are read`() throws {
        for start in stride(from: Day.newYear, to: Day.newYear.advanced(by: 1_461), by: 11) {
            let schedule = WidgetSchedule(readingAt: time(on: start, 12), clock: clock)
            let last = start.month.advanced(by: 1).days.upperBound
            for day in start...last {
                for unit in Period.Unit.allCases {
                    let period = try shown(unit, by: schedule, at: time(on: day, 12))
                    #expect(period == Period(unit, containing: day))
                    #expect(schedule.days.contains(period.days.lowerBound))
                    #expect(schedule.days.contains(period.days.upperBound))
                }
            }
            #expect(try shown(by: schedule, at: time(on: last.advanced(by: 1), 0)).day == nil)
        }
    }
}
