/// A week, a month or a year whose hours are added up.
public struct Period: Hashable, Sendable {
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

    /// The length of the period.
    public let unit: Unit
    /// The first day of the period.
    private let first: Day

    /// All days of the period.
    public var days: ClosedRange<Day> {
        first...advanced(by: 1).first.advanced(by: -1)
    }

    /// Creates the period of a length that a day lies in.
    public init(_ unit: Unit, containing day: Day) {
        self.unit = unit
        first =
            switch unit {
            case .week: day.advanced(by: -day.weekday.rawValue)
            case .month: day.month.first
            case .year: Month(1, of: day.month.year).first
            }
    }

    private init(_ unit: Unit, first: Day) {
        self.unit = unit
        self.first = first
    }

    /// Returns the period that lies a number of weeks, months or years after this one.
    public func advanced(by count: Int) -> Self {
        switch unit {
        case .week: Self(unit, first: first.advanced(by: count * Self.daysInWeek))
        case .month: Self(unit, first: first.month.advanced(by: count).first)
        case .year: Self(unit, first: Month(1, of: first.month.year + count).first)
        }
    }
}
