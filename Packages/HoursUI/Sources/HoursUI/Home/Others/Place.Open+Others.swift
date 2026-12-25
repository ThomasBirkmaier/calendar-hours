import HoursCore
import HoursScreen

extension Place.Open {
    /// Whether it takes the place of the line of the other calendars.
    var hidesOthers: Bool {
        switch self {
        case .hours(.week), .attendance, .settings: true
        case .hours, .remaining, .others, .other: false
        }
    }

    /// Whether it is the settings, with a question or without one.
    var isOfSettings: Bool { if case .settings = self { true } else { false } }

    /// The other calendar whose events it is, or nil for everything else.
    var calendar: CalendarID? { if case .other(let calendar, _) = self { calendar } else { nil } }

    /// Whether the list of all calendars can be there again after a step back.
    var leadsToList: Bool { isOfSettings || isOfOthers }

    /// Whether it is the list of all calendars, or a calendar that can have been opened there.
    var isOfOthers: Bool {
        switch self {
        case .others, .other: true
        case .hours, .attendance, .remaining, .settings: false
        }
    }
}
