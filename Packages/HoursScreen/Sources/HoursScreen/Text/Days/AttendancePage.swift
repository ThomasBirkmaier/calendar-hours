import HoursCore

/// The days behind an attendance rate or behind the on-site goal.
public struct AttendancePage: Hashable, Sendable {
    /// The weekdays of the week, the month or the year.
    public let days: Slot<[AttendanceDay]>
    /// The rates of the months of a year, or nothing for a week or a month.
    public let months: Slot<[PeriodPart]>

    /// Creates the page of a period, in which the person reads a day.
    init(of period: Period, at day: Day, _ facts: Facts, _ formats: Formats) {
        days = AttendanceDay.all(in: period, facts, formats)
        months =
            period.unit == .year
            ? PeriodPart.rates(of: period, at: day, facts, formats) : .nothing
    }
}
