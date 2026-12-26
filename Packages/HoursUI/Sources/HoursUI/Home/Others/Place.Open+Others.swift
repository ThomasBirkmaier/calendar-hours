import HoursCore
import HoursScreen

extension Place.Open {
    /// The other calendar whose events it is, or nil for everything else.
    var calendar: CalendarID? { if case .other(let calendar, _) = self { calendar } else { nil } }

    /// Whether it is the list of all calendars, or a calendar or the work, which stand in their
    /// line.
    var isOfOthers: Bool {
        switch self {
        case .work, .others, .other: true
        case .hours, .attendance, .remaining, .settings: false
        }
    }
}
