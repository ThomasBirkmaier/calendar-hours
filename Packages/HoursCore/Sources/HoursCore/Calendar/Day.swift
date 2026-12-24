/// A day of the Gregorian calendar, without a time of day and without a time zone.
///
/// Days are plain numbers, so that sums over days never depend on how long a day lasts.
public struct Day: Hashable, Sendable {
    /// The days since Monday, 1 January of the year 1.
    let number: Int

    /// The month that the day lies in.
    public var month: Month {
        Month(containing: self)
    }

    /// The number of the day in its month, from 1.
    public var numberInMonth: Int {
        number - month.first.number + 1
    }

    /// The day of the week.
    public var weekday: Weekday {
        Weekday(daysSinceMonday: number)
    }

    /// Creates the day with the position in a month, where 1 is the first day of the month.
    ///
    /// A position outside the month reaches into the months around it: 0 is the last day of the
    /// month before.
    public init(_ position: Int, in month: Month) {
        number = month.first.number + position - 1
    }

    init(number: Int) {
        self.number = number
    }
}

extension Day: Strideable {
    /// Returns the number of days from this day to another one, negative for an earlier one.
    public func distance(to other: Self) -> Int {
        other.number - number
    }

    /// Returns the day that lies a number of days after this one, before it for a negative number.
    public func advanced(by days: Int) -> Self {
        Self(number: number + days)
    }
}
