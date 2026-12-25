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

    /// Whether it is the list of all calendars, or a calendar that can have been opened there.
    var isOfOthers: Bool {
        switch self {
        case .others, .other: true
        case .hours, .attendance, .remaining, .settings: false
        }
    }

    /// The length of time that the list of all calendars covers, or nil for everything else.
    var unitOfList: Period.Unit? { if case .others(let unit) = self { unit } else { nil } }

    /// Whether all figures above the strip are as they are with nothing open.
    ///
    /// One other calendar shows its hours on the strip and leaves a month or a year open above it.
    var leavesFigures: Bool {
        switch self {
        case .other(_, .week): true
        case .hours, .attendance, .remaining, .settings, .others, .other: false
        }
    }
}
