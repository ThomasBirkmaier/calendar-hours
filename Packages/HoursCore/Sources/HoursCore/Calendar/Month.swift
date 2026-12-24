/// A month of a certain year in the Gregorian calendar.
public struct Month: Codable, Hashable, Sendable {
    /// The number of months in a year.
    static let countInYear = 12
    /// The months and the days in 400 years, after which the calendar repeats itself.
    private static let countInCycle = 4_800
    private static let daysInCycle = 146_097

    /// The months since January of the year 1.
    let number: Int

    /// The year that the month lies in.
    public var year: Int {
        Int((Double(number) / Double(Self.countInYear)).rounded(.down)) + 1
    }

    /// The number of the month in its year, from 1 for January to 12 for December.
    public var numberInYear: Int {
        number - (year - 1) * Self.countInYear + 1
    }

    /// The first day of the month.
    public var first: Day {
        GregorianYear(year).firstDay(ofMonth: numberInYear)
    }

    /// All days of the month.
    public var days: ClosedRange<Day> {
        first...advanced(by: 1).first.advanced(by: -1)
    }

    /// Creates the month with the position in a year, where 1 is January.
    ///
    /// A position outside 1 to 12 reaches into the years around it.
    public init(_ position: Int, of year: Int) {
        number = (year - 1) * Self.countInYear + position - 1
    }

    init(containing day: Day) {
        // The average length of a month leads to the month itself or to one of its neighbours.
        let guess = Self(number: day.number * Self.countInCycle / Self.daysInCycle)
        self = [guess.advanced(by: 1), guess].first { $0.first <= day } ?? guess.advanced(by: -1)
    }

    init(number: Int) {
        self.number = number
    }
}

extension Month: Strideable {
    /// Returns the number of months from this month to another one, negative for an earlier one.
    public func distance(to other: Self) -> Int {
        other.number - number
    }

    /// Returns the month that lies a number of months after this one.
    public func advanced(by months: Int) -> Self {
        Self(number: number + months)
    }
}
