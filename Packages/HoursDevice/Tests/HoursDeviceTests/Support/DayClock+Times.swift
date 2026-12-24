import Foundation
import HoursCore

extension DayClock {
    /// The clock of the time zone of the test run.
    static let current = Self(timeZone: .current)
    /// The clock of a time zone whose clocks change on 28 March and 31 October 2027.
    static let berlin = Self(timeZone: .berlin)

    /// Returns a time of a day on which the clocks do not change.
    func time(on day: Day, _ hour: Int, _ minute: Int = 0) -> Date {
        start(of: day) + TimeInterval(hour * 3_600 + minute * 60)
    }
}

extension TimeZone {
    /// Middle European time, or UTC on a system without time zones, where the tests then fail.
    static let berlin = Self(identifier: "Europe/Berlin") ?? .gmt
}
