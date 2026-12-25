import HoursCore
import HoursScreen

extension Place.Open {
    /// The step of the days on site that are open, or nil when none are.
    ///
    /// The days that a month still needs belong to those of the month.
    var rate: Step? {
        switch self {
        case .attendance: .tap(self)
        case .remaining: .tap(.attendance(.month))
        case .hours, .others, .other, .settings: nil
        }
    }
}
