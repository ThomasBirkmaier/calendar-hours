import HoursCore
import HoursScreen

extension Place {
    /// The length of time that the list of all calendars covers, or nil while it is not on show.
    ///
    /// The list stays while one of its calendars has the strip.
    var unitOfList: Period.Unit? { showsList ? unit : nil }

    /// Whether all figures above the strip are as they are with nothing open.
    ///
    /// One other calendar shows its hours on the strip and leaves a month, a year or the list of
    /// all calendars open above it.
    var leavesFigures: Bool {
        switch open {
        case .other(_, .week), nil: !showsList
        case .hours, .attendance, .remaining, .settings, .others, .other: false
        }
    }
}
