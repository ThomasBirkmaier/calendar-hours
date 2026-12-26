import HoursCore
import HoursScreen

extension Place.Open {
    /// The length of the period whose days on site are open, or nil when none are.
    ///
    /// The days that a month still needs belong to those of the month.
    var unitOnSite: Period.Unit? {
        switch self {
        case .attendance(let unit): unit
        case .remaining: .month
        case .hours, .work, .others, .other, .settings: nil
        }
    }
}
