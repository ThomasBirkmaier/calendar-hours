import Foundation
import Testing

@testable import HoursCore

struct TimeOfDayTests {
    private let clock: DayClock

    init() throws {
        clock = DayClock(timeZone: try #require(TimeZone(identifier: "Europe/Berlin")))
    }

    @Test(arguments: [2_000, 2_027])
    func `the time of day is that of a clock on the wall, also before the dates count`(year: Int) {
        let start = clock.start(of: Day(14, in: Month(1, of: year)))
        #expect(clock.timeOfDay(at: start) == 0)
        #expect(clock.timeOfDay(at: start + 27_000) == 27_000)
    }

    @Test
    func `a change of the clocks does not move it`() {
        let start = clock.start(of: Day(28, in: .march2027))
        #expect(clock.timeOfDay(at: start + 21_600) == 25_200)
    }
}
