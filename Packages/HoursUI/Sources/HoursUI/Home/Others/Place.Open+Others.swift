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

    /// Whether all figures above the strip are as they are with nothing open.
    ///
    /// The other calendars open on the strip. Below them, a month or a year stays open.
    var leavesFigures: Bool {
        switch self {
        case .others(.week), .other(_, .week): true
        case .hours, .attendance, .remaining, .settings, .others, .other: false
        }
    }
}
