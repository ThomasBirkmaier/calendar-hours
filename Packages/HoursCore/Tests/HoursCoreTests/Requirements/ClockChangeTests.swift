import Foundation
import HoursCore
import Testing

@Suite("Count the hours of the days on which the clocks change")
struct ClockChangeTests {
    /// The Sundays of 2027 on which the clocks change in Berlin.
    private static let forward = Day(28, in: .march2027)
    private static let back = Day(31, in: .init(10, of: 2_027))

    private var scenario = Scenario()

    init() throws {
        scenario.clock = DayClock(timeZone: try #require(TimeZone(identifier: "Europe/Berlin")))
    }

    @Test
    mutating func `[SR-b2fd07b05821/AK-f24b] a night is an hour shorter`() throws {
        work(on: Self.forward.advanced(by: -1), 22, on: Self.forward, 5)
        #expect(try scenario.shows(.week, of: Self.forward).actual == "7.0")
    }

    @Test
    mutating func `[SR-b2fd07b05821/AK-jvmt] a night is an hour longer`() throws {
        work(on: Self.back.advanced(by: -1), 22, on: Self.back, 7)
        #expect(try scenario.shows(.week, of: Self.back).actual == "9.0")
    }

    @Test(arguments: [(Self.forward, 22), (Self.back, 24)])
    mutating func `the day ends an hour earlier or later`(sunday: Day, lastHour: Int) throws {
        work(on: sunday, lastHour, on: sunday.advanced(by: 1), 1)
        #expect(try scenario.record(of: sunday).actual == .hours(1))
        #expect(try scenario.record(of: sunday.advanced(by: 1)).actual == .hours(1))
    }

    /// Adds a work event; the times are hours that have passed since the start of the days.
    private mutating func work(on first: Day, _ start: Int, on last: Day, _ end: Int) {
        let time = CalendarEvent.Time(
            from: scenario.clock.start(of: first).addingTimeInterval(Double(start) * 3_600),
            to: scenario.clock.start(of: last).addingTimeInterval(Double(end) * 3_600),
        )
        scenario.events.append(
            .init(calendar: Scenario.work, title: EventTitle("Release"), time: time)
        )
    }
}
