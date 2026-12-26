import HoursCore
import HoursScreen

extension Place.Open {
    /// Whether it is the list of all calendars, or a calendar or the work, which stand in their
    /// line.
    var isOfOthers: Bool {
        switch self {
        case .work, .others, .other: true
        case .hours, .attendance, .remaining, .settings: false
        }
    }
}
