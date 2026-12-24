public import HoursCore

/// How the screen names a week, a month or a year.
public struct PeriodName: Hashable, Sendable {
    private static let daysInWeek = Weekday.allCases.count

    /// The name, such as “This week”, “Week 43”, “October” or “2026”.
    public let title: String
    /// The first and the last day of a week, such as “19 – 25 Oct”, or nil for a longer period,
    /// whose name says it all.
    public let dates: String?

    /// Creates the name of a period.
    ///
    /// A month has no year in its name and a week none in its dates, because the year itself
    /// always stands beside them.
    public init(_ period: Period, today: Day, format: DateFormat) {
        let first = period.days.lowerBound
        switch period.unit {
        case .week:
            title =
                period.days.contains(today)
                ? Wording.Dates.thisWeek
                : Wording.Dates.week(format.number(Self.number(of: period)))
            dates = format.dates(period.days)
        case .month:
            title = first.month.name
            dates = nil
        case .year:
            title = format.number(first.month.year)
            dates = nil
        }
    }

    /// Returns the number of a week in the year that its Thursday lies in, as calendars with weeks
    /// from Monday count.
    private static func number(of week: Period) -> Int {
        let thursday = Weeks.thursday(of: Weeks.number(of: week.days.lowerBound))
        let year = Period(.year, containing: thursday)
        return year.days.lowerBound.distance(to: thursday) / daysInWeek + 1
    }
}
