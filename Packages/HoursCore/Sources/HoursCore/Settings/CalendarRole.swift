/// What a calendar is used for in the evaluation.
public enum CalendarRole: String, CaseIterable, Codable, Sendable {
    /// Holds the working time, the commutes and the sick days.
    case work
    /// Holds the vacation as all-day events.
    case vacation
    /// Holds the holidays as all-day events.
    case holidays
}
