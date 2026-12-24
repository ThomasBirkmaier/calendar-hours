import Foundation
import HoursCore
import HoursDevice
import Testing

@Suite("When a widget changes")
struct WidgetScheduleTests {
    private let clock = DayClock.berlin

    @Test
    func `the entries are the start, the age, the next day, the weeks and the month`() {
        let time = clock.time(on: .wednesday, 14, 20)
        let schedule = WidgetSchedule(readingAt: time, clock: clock)
        #expect(
            schedule.entries == [
                time,
                clock.time(on: .wednesday, 16, 20),
                clock.start(of: Day(14, in: .january2027)),
                clock.start(of: Day(18, in: .january2027)),
                clock.start(of: Day(25, in: .january2027)),
                clock.start(of: Day(1, in: .february2027)),
                clock.start(of: Day(8, in: .february2027)),
                clock.start(of: Day(15, in: .february2027)),
                clock.start(of: Day(22, in: .february2027)),
            ]
        )
        #expect(schedule.oldFrom == clock.time(on: .wednesday, 16, 20))
        #expect(schedule.nextReading == clock.time(on: .wednesday, 14, 50))
    }

    @Test
    func `a time that starts a day, a week and a month at once is one entry`() {
        let time = clock.time(on: Day(31, in: .january2027), 22)
        let schedule = WidgetSchedule(readingAt: time, clock: clock)
        #expect(schedule.oldFrom == clock.start(of: Day(1, in: .february2027)))
        #expect(schedule.entries.count == 5)
    }

    @Test
    func `an entry starts with the day when the clocks change`() {
        let saturday = Day(27, in: Month(3, of: 2_027))
        let schedule = WidgetSchedule(readingAt: clock.time(on: saturday, 23, 30), clock: clock)
        let monday = clock.start(of: saturday.advanced(by: 2))
        #expect(schedule.entries.contains(monday))
        #expect(schedule.entries.contains(monday - 23 * 3_600))
    }

    @Test(arguments: [Day.wednesday, Day(31, in: .january2027), Day(1, in: .january2027)])
    func `without a new reading each day until the end of the next month has its week and month`(
        today: Day
    ) async {
        let time = clock.time(on: today, 18)
        let schedule = WidgetSchedule(readingAt: time, clock: clock)
        let reading = await HoursReader(FakeSource())
            .read(
                [schedule.days],
                settings: FakeSource.settings(),
                timeZone: .berlin,
                at: time,
            )
        let shown = schedule.entries.map(clock.day)
        for day in today...Period(.month, containing: today).advanced(by: 1).days.upperBound {
            for unit in [Period.Unit.week, .month] {
                let period = Period(unit, containing: day)
                let entry = shown.last { $0 <= day }
                #expect(entry.map { Period(unit, containing: $0) } == period)
                #expect(reading.evaluation?.summary(of: period)?.actual == .zero)
            }
        }
    }
}
