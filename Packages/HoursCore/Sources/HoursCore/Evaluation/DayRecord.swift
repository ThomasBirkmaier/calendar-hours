/// What the calendars say about one day.
public struct DayRecord: Hashable, Sendable {
    /// Where a day counts for the attendance rate.
    public enum Attendance: Sendable {
        /// The user commuted, or the day is off.
        case onSite
        /// The user worked without a commute.
        case elsewhere
    }

    /// The day.
    public let day: Day
    /// The time on the day that at least one work event covers.
    public let actual: Duration
    /// The part of the weekly target that falls on the day, or nil at a weekend or when no weekly
    /// target applies.
    public let target: Duration?
    /// Why no work has to be done on the day, or nil when it is an ordinary day.
    public let dayOff: DayOff?
    /// How the day counts for the attendance rate, or nil when it does not count.
    public let attendance: Attendance?
}
