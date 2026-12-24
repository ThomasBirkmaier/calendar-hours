/// The sums over the days of a period.
public struct HoursSummary: Hashable, Sendable {
    /// The period whose days are added up.
    public let period: Period
    /// The time that at least one work event covers.
    public let actual: Duration
    /// The hours to be worked, or nil when no weekly target applies on any weekday.
    public let target: Duration?
    /// The share of the attendance days, or nil when no day is recorded.
    public let attendance: AttendanceRate?
    /// The time that the events of each other calendar cover, without calendars that cover none.
    public let otherCalendars: [CalendarID: Duration]

    /// The actual hours minus the target hours, or nil without target hours.
    public var difference: Duration? {
        target.map { actual - $0 }
    }
}
