import HoursDevice

extension CalendarAccess {
    /// What the app says about the access.
    var text: String {
        switch self {
        case .undecided: "The calendar access is not decided yet."
        case .granted: "The app may read the calendars."
        case .denied: "The calendar access is missing."
        }
    }
}
