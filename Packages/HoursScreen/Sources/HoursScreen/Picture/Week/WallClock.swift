import Foundation
import HoursCore

/// The clock on the wall beside the days of a week: how it writes its hours, and what it shows now.
struct WallClock {
    /// How each hour of the day is written.
    let hours: [String]
    /// The day that it is.
    let day: Day
    /// The time that it is, in hours since midnight.
    let hour: Double

    /// Creates the clock that tells a time in the time zone of the calendars.
    init(_ hours: [String], at time: Date, _ clock: DayClock) {
        self.hours = hours
        day = clock.day(of: time)
        hour = clock.hour(at: time)
    }
}
