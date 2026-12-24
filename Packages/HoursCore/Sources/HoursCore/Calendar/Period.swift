/// A week, a month or a year whose hours are added up.
public enum Period: Hashable, Sendable {
    /// The week from a Monday to the Sunday after it.
    case week(monday: Day)
    /// A month.
    case month(Month)
    /// A year.
    case year(Int)

    /// The length of a period.
    public enum Unit: CaseIterable, Sendable {
        /// Monday to Sunday.
        case week
        /// The first to the last day of a month.
        case month
        /// January to December.
        case year
    }

    private static let daysInWeek = Weekday.allCases.count

    /// All days of the period.
    public var days: ClosedRange<Day> {
        switch self {
        case .week(let monday):
            monday...monday.advanced(by: Self.daysInWeek - 1)
        case .month(let month):
            month.days
        case .year(let year):
            Month(1, of: year).first...Month(1, of: year + 1).first.advanced(by: -1)
        }
    }

    /// Creates the period of a length that a day lies in.
    public init(_ unit: Unit, containing day: Day) {
        switch unit {
        case .week: self = .week(monday: day.advanced(by: -day.weekday.rawValue))
        case .month: self = .month(day.month)
        case .year: self = .year(day.month.year)
        }
    }

    /// Returns the period that lies a number of weeks, months or years after this one.
    public func advanced(by count: Int) -> Self {
        switch self {
        case .week(let monday): .week(monday: monday.advanced(by: count * Self.daysInWeek))
        case .month(let month): .month(month.advanced(by: count))
        case .year(let year): .year(year + count)
        }
    }
}
