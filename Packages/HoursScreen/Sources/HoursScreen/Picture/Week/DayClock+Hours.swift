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
}
