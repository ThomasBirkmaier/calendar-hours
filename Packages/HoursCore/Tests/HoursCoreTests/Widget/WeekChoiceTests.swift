import Foundation
import HoursCore
import Testing

@Suite("The week that somebody has chosen in a widget")
struct WeekChoiceTests {
    private static let listed = 4
    private static let january4 = Day(4, in: .january2027)

    private let clock = DayClock(timeZone: .current)

    private func time(on day: Day, _ hour: Int, _ minute: Int = 0) -> Date {
        clock.start(of: day) + Double(at(hour, minute) * 60)
    }

    private func week(of day: Day) -> Period { Period(.week, containing: day) }

    /// Returns the schedule of a widget that lists four weeks.
    private func schedule(readAt time: Date, _ choice: WeekChoice?) -> WidgetSchedule {
        WidgetSchedule(readingAt: time, clock: clock, listing: Self.listed, choice: choice)
    }

    /// Returns the week that is read at a time, or nil when it is the present one.
    private func chosen(by schedule: WidgetSchedule, at time: Date) throws -> Period? {
        try #require(schedule.entries.last { $0.date <= time }).chosenWeek
    }

    @Test
    func `[SR-f39de8e05772/AK-md0k] [SR-f39de8e05772/AK-m3v4] it stays for five minutes`() throws {
        let choice = WeekChoice(week(of: Self.january4), at: time(on: .wednesday, 10))
        // The widget looks at the calendars a moment after the tap.
        for read in [choice.time, choice.time + 2, choice.time + 299] {
            let schedule = schedule(readAt: read, choice)
            #expect(try chosen(by: schedule, at: read) == choice.week)
            #expect(try chosen(by: schedule, at: choice.time + 299) == choice.week)
            #expect(try chosen(by: schedule, at: choice.time + 300) == nil)
        }
    }

    @Test
    func `[SR-f39de8e05772/AK-yhgy] the last tap counts, with five minutes of its own`() throws {
        let december21 = Day(21, in: .december2026)
        let choice = WeekChoice(week(of: december21), at: time(on: .wednesday, 10, 4))
        let schedule = schedule(readAt: choice.time, choice)
        #expect(try chosen(by: schedule, at: time(on: .wednesday, 10, 8)) == choice.week)
        #expect(try chosen(by: schedule, at: time(on: .wednesday, 10, 9)) == nil)
    }

    @Test
    func `one more entry follows, for its end, and the next reading stays`() {
        let time = time(on: .wednesday, 10)
        let usual = schedule(readAt: time, nil)
        let schedule = schedule(readAt: time, WeekChoice(week(of: Self.january4), at: time))
        #expect(schedule.entries.map(\.date) == (usual.entries.map(\.date) + [time + 300]).sorted())
        #expect(schedule.entries.first?.chosenWeek != nil)
        #expect(schedule.entries.dropFirst().allSatisfy { $0.chosenWeek == nil })
        #expect(usual.entries.allSatisfy { $0.chosenWeek == nil })
        #expect(schedule.nextReading == usual.nextReading)
    }

    @Test(
        arguments: [
            // The present week and the next one.
            (.wednesday, 0), (Day(18, in: .january2027), 0),
            // One that has ended, and one from a clock that was set back since.
            (january4, 300), (january4, -1),
        ] as [(Day, TimeInterval)]
    )
    func `a present, a later, an old and a future choice count for nothing`(
        day: Day,
        age: TimeInterval,
    ) {
        let time = time(on: .wednesday, 10)
        let choice = WeekChoice(week(of: day), at: time - age)
        #expect(schedule(readAt: time, choice) == schedule(readAt: time, nil))
    }

    @Test
    func `at midnight before a Monday it stays, and then the new week is there`() {
        let time = time(on: .sunday, 23, 58)
        let monday = Day(18, in: .january2027)
        let choice = WeekChoice(week(of: Self.january4), at: time)
        let entries = schedule(readAt: time, choice).entries.prefix(3)
        #expect(entries.map(\.date) == [time, clock.start(of: monday), time + 300])
        #expect(entries.map(\.day) == [.sunday, monday, monday])
        #expect(entries.map(\.chosenWeek) == [choice.week, choice.week, nil])
    }

    @Test
    func `the present week that was tapped before midnight is no choice after it`() {
        let choice = WeekChoice(week(of: .sunday), at: time(on: .sunday, 23, 58))
        let monday = time(on: Day(18, in: .january2027), 0, 1)
        #expect(schedule(readAt: monday, choice) == schedule(readAt: monday, nil))
    }

    @Test(arguments: [
        // In January the list reaches into the year before.
        (Day.wednesday, 0, Day(14, in: .december2026)),
        (.wednesday, 1, Day(7, in: .december2026)),
        (.wednesday, 52, Day(15, in: Month(12, of: 2_025))),
        (Day(14, in: Month(10, of: 2_026)), 0, Day(1, in: Month(1, of: 2_026))),
    ])
    func `it reads back to the weeks of the list`(today: Day, back: Int, first: Day) {
        let time = time(on: today, 12)
        let choice = WeekChoice(week(of: today).advanced(by: -back), at: time)
        let schedule = schedule(readAt: time, choice)
        #expect(schedule.days.lowerBound == first)
        let without = WidgetSchedule(readingAt: time, clock: clock)
        #expect(schedule.days.upperBound == without.days.upperBound)
    }

    @Test
    func `whatever week is read, it and the weeks before it are in the reading`() {
        for (weeks, start) in stride(from: Day.newYear, to: .newYear.advanced(by: 1_461), by: 11)
            .enumerated()
        {
            let time = time(on: start, 23, 57)
            // Every third time the present week is read.
            let back = weeks.isMultiple(of: 3) ? nil : week(of: start).advanced(by: -weeks)
            let schedule = schedule(readAt: time, back.map { WeekChoice($0, at: time) })
            #expect(schedule.entries.first?.chosenWeek == back)
            for entry in schedule.entries {
                guard let day = entry.day else { continue }
                let read = entry.chosenWeek ?? week(of: day)
                let last = read.advanced(by: -Self.listed)
                #expect(schedule.days.contains(last.days.lowerBound))
                #expect(schedule.days.contains(read.days.upperBound))
            }
        }
    }
}
