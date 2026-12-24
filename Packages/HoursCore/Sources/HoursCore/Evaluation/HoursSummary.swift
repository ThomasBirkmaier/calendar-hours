/// The sums over the days of a period.
public struct HoursSummary: Hashable, Sendable {
    /// The period whose days are added up.
    public let period: Period
    /// The time that at least one work event covers, or nil while a work calendar is missing.
    public let actual: Duration?
    /// The hours to be worked, or nil when no weekly target applies on any weekday or a missing
    /// calendar could make days off.
    public let target: Duration?
    /// The share of the attendance days, or nil when no day is recorded or a missing calendar could
    /// make days off.
    public let attendance: AttendanceRate?
    /// The time that the events of each other calendar cover, without the calendars that have no
    /// timed event in the period.
    ///
    /// They have no order. The views name the calendars by their hours in the year, the most first,
    /// and with the same hours by their names, which are not part of the evaluation.
    public let otherCalendars: [CalendarID: Duration]
}
