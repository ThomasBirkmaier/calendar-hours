public import HoursCore

/// Whose titles can open, each with its hours.
public enum TitleSource: Hashable, Sendable {
    /// The work, which is none of the other calendars.
    case work
    /// One of the other calendars.
    case calendar(CalendarID)

    /// The other calendar, or nil for the work.
    public var calendar: CalendarID? {
        if case .calendar(let calendar) = self { calendar } else { nil }
    }

    /// Returns what a tap on it opens for periods of a length.
    func titles(in unit: Period.Unit) -> Place.Open {
        switch self {
        case .work: .work(unit)
        case .calendar(let calendar): .other(calendar, unit)
        }
    }
}
