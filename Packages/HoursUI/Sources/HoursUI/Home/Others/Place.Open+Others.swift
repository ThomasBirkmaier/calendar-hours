import HoursCore
import HoursScreen

extension Place.Open {
    /// The other calendar whose events it is, or nil for everything else.
    var calendar: CalendarID? { if case .other(let calendar, _) = self { calendar } else { nil } }

    /// Whether it is the list of all calendars, or a calendar that can have been opened there.
    var isOfOthers: Bool {
        switch self {
        case .others, .other: true
        case .hours, .attendance, .remaining, .settings: false
        }
    }
}
