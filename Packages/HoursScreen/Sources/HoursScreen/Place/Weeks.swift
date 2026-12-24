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

    /// Returns all weeks that share at least one day with a period.
    static func touching(_ period: Period) -> ClosedRange<Int> {
        number(of: period.days.lowerBound)...number(of: period.days.upperBound)
    }

    /// Returns the Thursday of a week, which says to which month and to which year it belongs.
    static func thursday(of number: Int) -> Day {
        week(number).days.lowerBound.advanced(by: daysToThursday)
    }

    /// Returns the day that stands for a period when the person comes there.
    ///
    /// It is today when the period holds today, so the month and the year beside the week of today
    /// are those of today. Otherwise it is the first Thursday, so each month and each year can be
    /// reached week by week.
    static func anchor(of period: Period, today: Day) -> Day {
        guard !period.days.contains(today) else { return today }
        return thursday(of: number(of: period.days.lowerBound.advanced(by: daysToThursday)))
    }
}
