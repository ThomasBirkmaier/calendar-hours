/// What the calendars say about one day.
public struct DayRecord: Hashable, Sendable {
    /// What a recorded day is for the attendance rate.
    public enum Attendance: Sendable {
        /// A commute event starts on the day.
        case onSite
        /// The day is off and no commute event starts on it, which counts as attendance.
        case dayOff
        /// A work event starts on the day, but no commute event does.
        case atHome
    }

    /// The day.
    public let day: Day
    /// The time on the day that at least one work event covers.
    public let actual: Duration
    /// The time on the day that at least one of its events covers.
    ///
    /// It never says that a commute calendar is missing. Only the sum of a period does.
    public let withCommute: Duration
    /// The part of the weekly target that falls on the day, or nil at a weekend, when no weekly
    /// target applies or when a missing calendar could make it a day off.
    public let target: Duration?
    /// Why no work has to be done on the day, or nil when no calendar that was found says so.
    public let dayOff: DayOff?
    /// What the day is for the attendance rate, or nil when it is no recorded day, the user does
    /// not use days on site or a missing calendar could make it another one.
    ///
    /// A day on site stays one whatever is missing.
    public let attendance: Attendance?
    /// The work events and commute events that touch the day, the earliest one first.
    public let events: [CountedEvent]
}
