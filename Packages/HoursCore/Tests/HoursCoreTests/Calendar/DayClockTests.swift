import Foundation
import HoursCore
import Testing

@Suite("Days in a time zone")
struct DayClockTests {
    private static let zones = [
        "Europe/Berlin", "America/Santiago", "Pacific/Auckland", "Asia/Kolkata",
    ]

    @Test(arguments: zones)
    func `each day starts where the day before ends`(zone: String) throws {
        let clock = DayClock(timeZone: try #require(TimeZone(identifier: zone)))
        for day in Period(.year, containing: .monday).days {
            let interval = clock.interval(of: day)
            #expect(clock.day(of: interval.start) == day)
            #expect(clock.day(of: interval.end - 1) == day)
            #expect(clock.day(of: interval.end) == day.advanced(by: 1))
        }
    }

    @Test(arguments: zones)
    func `the start of a day names this day when it is written in the zone of the clock`(
        zone: String
    ) throws {
        let clock = DayClock(timeZone: try #require(TimeZone(identifier: zone)))
        let weekday = Date.FormatStyle(locale: Locale(identifier: "en"), timeZone: clock.timeZone)
            .weekday(.wide)
        #expect(clock.start(of: .monday).formatted(weekday) == "Monday")
    }

    @Test
    func `a day lasts 23 or 25 hours when the clocks change`() throws {
        let clock = DayClock(timeZone: try #require(TimeZone(identifier: "Europe/Berlin")))
        let hours = [Day(28, in: .march2027), Day(31, in: Month(10, of: 2_027))]
            .map { day in
                clock.interval(of: day).duration / 3_600
            }
        #expect(hours == [23, 25])
    }

    @Test
    func `several days last from the start of the first to the end of the last one`() throws {
        let clock = DayClock(timeZone: try #require(TimeZone(identifier: "Europe/Berlin")))
        let year = clock.interval(of: Period(.year, containing: .monday).days)
        #expect(year.start == clock.start(of: .newYear))
        #expect(clock.day(of: year.end - 1) == Day(31, in: Month(12, of: 2_027)))
        #expect(clock.day(of: year.end) == Day(1, in: Month(1, of: 2_028)))
        let weekOfChange = Day(22, in: .march2027)...Day(28, in: .march2027)
        #expect(clock.interval(of: weekOfChange).duration == 7 * 86_400 - 3_600)
    }

    @Test
    func `an event that ends at midnight stays on its day`() {
        let clock = DayClock(timeZone: .current)
        #expect(clock.days(in: clock.interval(of: .monday)) == .monday ... .monday)
    }

    @Test
    func `an event over several days that ends at midnight reaches the day before`() {
        let clock = DayClock(timeZone: .current)
        let start = clock.start(of: .monday) + 3_600
        let event = DateInterval(start: start, end: clock.start(of: .friday))
        #expect(clock.days(in: event) == .monday ... .thursday)
    }

    @Test
    func `an event without a duration lies on one day`() {
        let clock = DayClock(timeZone: .current)
        let moment = DateInterval(start: clock.start(of: .monday), duration: 0)
        #expect(clock.days(in: moment) == .monday ... .monday)
    }
}
