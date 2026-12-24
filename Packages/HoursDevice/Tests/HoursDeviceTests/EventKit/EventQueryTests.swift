import Foundation
import HoursCore
import Testing

@testable import HoursDevice

@Suite("Questions that EventKit answers in full")
struct EventQueryTests {
    private static let fourYears = 1_461

    private let clock = DayClock.berlin

    @Test
    func `a year is one question from its first to its last moment`() throws {
        let year = Period(.year, containing: .monday)
        let queries = EventQuery.queries(for: year.days, clock: clock)
        let query = try #require(queries.first)
        #expect(queries.count == 1)
        #expect(query.interval.start == clock.start(of: Day(1, in: .january2027)))
        #expect(query.interval.end == clock.start(of: Day(1, in: Month(1, of: 2_028))))
    }

    @Test
    func `a single day is a question of its own length`() {
        let clocksForward = Day(28, in: Month(3, of: 2_027))
        let queries = EventQuery.queries(for: clocksForward...clocksForward, clock: clock)
        #expect(queries.map(\.interval.duration) == [23 * 3_600])
    }

    @Test
    func `ten years are several questions without a gap and none above four years`() {
        let days = Day(1, in: .january2027)...Day(31, in: Month(12, of: 2_036))
        let intervals = EventQuery.queries(for: days, clock: clock).map(\.interval)
        #expect(intervals.count == 3)
        #expect(intervals.first?.start == clock.start(of: days.lowerBound))
        #expect(intervals.last?.end == clock.start(of: days.upperBound.advanced(by: 1)))
        #expect(intervals.dropFirst().map(\.start) == intervals.dropLast().map(\.end))
        for interval in intervals {
            let first = clock.day(of: interval.start)
            #expect(first.distance(to: clock.day(of: interval.end)) < Self.fourYears)
        }
    }

    @Test
    func `an event between two questions belongs to the one in which it starts`() throws {
        let days = Day(1, in: .january2027)...Day(31, in: Month(12, of: 2_036))
        let queries = EventQuery.queries(for: days, clock: clock)
        let border = try #require(queries.first?.interval.end)
        #expect(queries.map { $0.owns(eventFrom: border - 1) } == [true, false, false])
        #expect(queries.map { $0.owns(eventFrom: border) } == [true, true, false])
        let before = clock.start(of: days.lowerBound) - 1
        #expect(queries.map { $0.owns(eventFrom: before) } == [true, false, false])
    }
}
