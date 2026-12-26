import Foundation
import HoursCore

extension DayClock {
    /// The seconds in an hour.
    static let hour = 3_600.0
    /// The end of a day in hours.
    static let midnight = 24.0

    /// Returns the hours since midnight that a clock on the wall shows at a moment.
    func hour(at moment: Date) -> Double {
        timeOfDay(at: moment) / Self.hour
    }

    /// Returns the part of a time that lies in a day, as a clock on the wall shows it, in hours
    /// since midnight, or nil when no part does.
    func hours(of time: DateInterval, on day: Day) -> ClosedRange<Double>? {
        let hours = interval(of: day)
        return time.intersection(with: hours).map { self.hours(of: $0, within: hours) }
    }

    /// Returns a time that lies in a day, as a clock on the wall shows it, in hours since midnight.
    func hours(of time: DateInterval, within day: DateInterval) -> ClosedRange<Double> {
        let start = hour(at: time.start)
        // When the clocks go back, an end can show an earlier time than its start.
        return start...max(start, time.end == day.end ? Self.midnight : hour(at: time.end))
    }
}
