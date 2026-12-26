/// The sums over the days of a period.
public struct HoursSummary: Hashable, Sendable {
    /// The period whose days are added up.
    public let period: Period
    /// The time that at least one work event covers, or nil while a work calendar is missing.
    public let actual: Duration?
    /// The time that at least one work event or commute event covers, or nil without a commute
    /// event and while a calendar of either kind is missing.
    ///
    /// It is one measurement, so where both overlap no minute counts twice.
    public let withCommute: Duration?
    /// The hours to be worked, or nil when no weekly target applies on any weekday or a missing
    /// calendar could make days off.
    public let target: Duration?
    /// The share of the attendance days, or nil when no day is recorded, the user does not use days
    /// on site or a missing calendar could make days off or on site.
    public let attendance: AttendanceRate?
    /// The time that the events of each other calendar cover, without the calendars that have no
    /// timed event in the period.
    ///
    /// They have no order. `Evaluation.otherCalendars` says in which one the calendars are named.
    public let otherCalendars: [CalendarID: Duration]
}
