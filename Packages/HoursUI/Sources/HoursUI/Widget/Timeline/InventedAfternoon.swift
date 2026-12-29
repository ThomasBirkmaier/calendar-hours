import Foundation
import HoursCore

/// Scratch: Wednesday, 14 October 2026, from 16:00 on.
///
/// The afternoon begins when the process of the widget looks at its clock for the first time, and
/// goes on from there. What people choose is kept with the real time, so another process, in which
/// the afternoon begins anew, still knows how long ago that was.
enum InventedAfternoon {
    private static let (date, october, year) = (14, 10, 2_026)
    /// The seconds from midnight to 16:00.
    private static let start = 57_600.0

    /// The day, around which the invented calendars lie as well.
    static let day = Day(date, in: Month(october, of: year))
    /// Its clock.
    static let clock = DayClock(timeZone: .gmt)
    /// The seconds from the real time to the invented one, less than 0 when it is later than that.
    static let ahead = (clock.start(of: day) + start).timeIntervalSinceNow
}
