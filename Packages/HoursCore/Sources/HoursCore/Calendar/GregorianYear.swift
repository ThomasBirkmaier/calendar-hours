/// A year of the Gregorian calendar and the rules that say when its months start.
struct GregorianYear: Hashable, Sendable {
    private static let long = 31
    private static let short = 30
    private static let february = 28
    /// The lengths of the months in a year without a leap day.
    private static let monthLengths = [
        long, february, long, short, long, short, long, long, short, long, short, long,
    ]
    /// The days before each month in such a year, and before the next year.
    private static let daysBefore = monthLengths.reduce(into: [0]) { days, length in
        days.append((days.last ?? 0) + length)
    }
    private static let monthsUpToLeapDay = 2
    private static let leapCycle = 4
    private static let centuryCycle = 100
    private static let fullCycle = 400

    let number: Int

    private var isLeap: Bool {
        number.isMultiple(of: Self.leapCycle)
            && (!number.isMultiple(of: Self.centuryCycle) || number.isMultiple(of: Self.fullCycle))
    }

    private var first: Day {
        let before = number - 1
        let length = Self.daysBefore[Self.monthLengths.count]
        return Day(
            number: before * length
                + before / Self.leapCycle
                - before / Self.centuryCycle
                + before / Self.fullCycle
        )
    }

    init(_ number: Int) {
        self.number = number
    }

    func firstDay(ofMonth month: Int) -> Day {
        let monthsBefore = month - 1
        let leapDays = isLeap && monthsBefore >= Self.monthsUpToLeapDay ? 1 : 0
        return first.advanced(by: Self.daysBefore[monthsBefore] + leapDays)
    }
}
