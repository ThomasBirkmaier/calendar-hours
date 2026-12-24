import HoursCore

extension Day {
    /// Every weekday from 2026 to 2036.
    static let weekdays = (Self(1, 1, 2_026)...Self(31, 12, 2_036)).filter(\.weekday.isWorkingDay)

    /// Creates the day with a number in a month of a year.
    init(_ number: Int, _ month: Int, _ year: Int) {
        self.init(number, in: Month(month, of: year))
    }
}
