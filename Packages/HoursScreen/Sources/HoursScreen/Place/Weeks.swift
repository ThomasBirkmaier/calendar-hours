public import HoursCore

/// The weeks as numbers on the strip, counted from a Monday, so that the strip has no ends.
public enum Weeks {
    private static let firstYear = 2_001
    private static let start = Day(1, in: Month(1, of: firstYear))
    private static let length = Weekday.allCases.count
    private static let daysToThursday = 3

    /// Returns the number of the week that a day lies in.
    public static func number(of day: Day) -> Int {
        let monday = Period(.week, containing: day).days.lowerBound
        return start.distance(to: monday) / length
    }

    /// Returns the week with a number.
    public static func week(_ number: Int) -> Period {
        Period(.week, containing: start.advanced(by: number * length))
    }

    /// Returns the Thursday of a week, which says to which month and to which year it belongs.
    static func thursday(of number: Int) -> Day {
        week(number).days.lowerBound.advanced(by: daysToThursday)
    }
}
