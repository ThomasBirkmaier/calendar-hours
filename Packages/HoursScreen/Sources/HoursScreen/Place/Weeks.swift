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
    static func touching(_ period: Period) -> ClosedRange<Int> { touching(period.days) }

    /// Returns all weeks that hold at least one of some days.
    static func touching(_ days: ClosedRange<Day>) -> ClosedRange<Int> {
        number(of: days.lowerBound)...number(of: days.upperBound)
    }

    /// Returns the number of the first week whose Thursday lies in a period.
    ///
    /// The week belongs to this month or year as calendars with numbers for the weeks count, and
    /// the fourth day of a period always lies in it.
    static func first(in period: Period) -> Int {
        number(of: period.days.lowerBound.advanced(by: daysToThursday))
    }

    /// Returns the Thursday of a week, which says to which month and to which year it belongs.
    static func thursday(of number: Int) -> Day {
        week(number).days.lowerBound.advanced(by: daysToThursday)
    }

    /// Returns the day that stands for a week when the person comes there.
    ///
    /// It is today when the week holds today, so the month and the year beside this week are those
    /// of today. Otherwise it is the Thursday.
    static func anchor(in week: Int, today: Day) -> Day {
        self.week(week).days.contains(today) ? today : thursday(of: week)
    }

    /// Returns the day that stands for a period when the person goes there.
    ///
    /// It is today when the period holds today, otherwise the Thursday of its first week. That one
    /// always lies in the period, also when today lies in the same week but not in the period.
    static func entry(to period: Period, today: Day) -> Day {
        period.days.contains(today) ? today : thursday(of: first(in: period))
    }
}
