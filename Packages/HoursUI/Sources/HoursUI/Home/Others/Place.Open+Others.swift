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
}
