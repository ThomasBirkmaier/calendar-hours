/// Why no work has to be done on a weekday.
public struct DayOff: Hashable, Sendable {
    /// The kinds of reasons.
    ///
    /// When several apply to one day, the first one counts.
    public enum Reason: Comparable, Sendable {
        /// A non-working holiday.
        case holiday
        /// Sickness.
        case sickness
        /// Vacation.
        case vacation
    }

    /// The kind of reason.
    public let reason: Reason
    /// The title of the event that names the reason.
    public let title: EventTitle
}
