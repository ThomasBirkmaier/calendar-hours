/// The figures of a period as the views show them.
///
/// The units are left to the views.
public struct ReportText: Hashable, Sendable {
    /// The actual hours, or nil when they are not known.
    public let actual: String?
    /// The target hours, or nil when there are none.
    public let target: String?
    /// The actual hours minus the target hours, or nil where the period shows none.
    public let difference: String?
    /// The attendance rate in percent, or nil when no day is recorded.
    public let attendance: String?
    /// The hours of each other calendar that has a timed event in the period, in no order.
    public let otherCalendars: [CalendarID: String]

    /// Creates the texts for the sums of a period.
    ///
    /// Only a week shows the difference.
    public init(_ summary: HoursSummary, format: HoursFormat) {
        actual = summary.actual.map(format.hours)
        target = summary.target.map(format.hours)
        if summary.period.unit == .week, let worked = summary.actual, let planned = summary.target {
            difference = format.difference(worked, planned)
        } else {
            difference = nil
        }
        attendance = summary.attendance.map(format.percent)
        otherCalendars = summary.otherCalendars.mapValues(format.hours)
    }
}
