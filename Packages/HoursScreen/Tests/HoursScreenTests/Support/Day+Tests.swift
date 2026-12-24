import HoursCore

extension Day {
    /// Creates the day with a number in a month of a year.
    init(_ number: Int, _ month: Int, _ year: Int) {
        self.init(number, in: Month(month, of: year))
    }
}
