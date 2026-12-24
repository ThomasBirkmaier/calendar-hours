/// The figures of a period as the views show them.
///
/// The units are left to the views.
public struct ReportText: Hashable, Sendable {
    /// The actual hours.
    public let actual: String
    /// The target hours, or nil when no weekly target applies.
    public let target: String?
    /// The actual hours minus the target hours, or nil where the period shows none.
    public let difference: String?
    /// The attendance rate in percent, or nil when no day is recorded.
    public let attendance: String?
    /// The hours of each other calendar that has any.
    public let otherCalendars: [CalendarID: String]

    /// Creates the texts for the sums of a period.
    ///
    /// Only a week shows the difference.
    public init(_ summary: HoursSummary, format: HoursFormat) {
        actual = format.hours(summary.actual)
        target = summary.target.map(format.hours)
        difference = summary.period.unit == .week ? summary.difference.map(format.signedHours) : nil
        attendance = summary.attendance.map(format.percent)
        otherCalendars = summary.otherCalendars.mapValues(format.hours)
    }
}
