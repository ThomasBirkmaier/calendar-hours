import HoursCore

/// The months as numbers, so that the frame around one can go evenly to the next one.
enum Months {
    private static let firstYear = 2_001
    private static let start = Month(1, of: firstYear)

    /// Returns the number of a month.
    static func number(of month: Month) -> Int { start.distance(to: month) }

    /// Returns the month with a number.
    static func month(_ number: Int) -> Period {
        Period(.month, containing: start.advanced(by: number).first)
    }
}
