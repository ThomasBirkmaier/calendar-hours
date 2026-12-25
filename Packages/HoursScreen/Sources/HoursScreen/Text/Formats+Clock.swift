import Foundation
import HoursCore

extension Formats {
    /// The whole hours of a day as a clock shows them, from midnight on.
    ///
    /// The day and the time zone are any without a change of the clocks.
    var wholeHours: [String] {
        let clock = DayClock(timeZone: .gmt)
        return (0..<Int(DayClock.midnight))
            .map { hour in
                let moment = Date(timeIntervalSinceReferenceDate: Double(hour) * DayClock.hour)
                return times.time(moment, clock: clock)
            }
    }
}
