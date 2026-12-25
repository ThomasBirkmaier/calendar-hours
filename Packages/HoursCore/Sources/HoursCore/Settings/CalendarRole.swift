/// What a calendar is used for in the evaluation.
public enum CalendarRole: String, CaseIterable, Sendable {
    /// Holds the working time as timed events and the sick days as all-day events.
    case work
    /// Holds the vacation as all-day events.
    case vacation
    /// Holds the holidays as all-day events.
    case holidays
    /// Holds the commutes as timed events.
    case commute

    /// Whether the events of its calendars count by their time, and not as whole days.
    public var isTimed: Bool {
        switch self {
        case .work, .commute: true
        case .vacation, .holidays: false
        }
    }
}
