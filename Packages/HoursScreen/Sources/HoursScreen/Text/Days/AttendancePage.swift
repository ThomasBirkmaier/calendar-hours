import HoursCore

/// The days behind an attendance rate or behind the on-site goal.
public struct AttendancePage: Hashable, Sendable {
    /// The letters of the weekdays from Monday to Friday, one for each row of the days.
    public let letters: [String]
    /// The weekdays of the week, the month or the year.
    public let days: Slot<[AttendanceDay]>

    /// Creates the page of a period.
    init(of period: Period, _ facts: Facts, _ formats: Formats) {
        letters = Weekday.allCases.filter(\.isWorkingDay).map(\.letter)
        days = AttendanceDay.all(in: period, facts, formats)
    }
}
