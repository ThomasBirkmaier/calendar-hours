/// A year of the Gregorian calendar and the rules that say when its months start.
struct GregorianYear: Hashable, Sendable {
    private static let long = 31
    private static let short = 30
    private static let february = 28
    /// The lengths of the months in a year without a leap day.
    private static let monthLengths = [
        long, february, long, short, long, short, long, long, short, long, short, long,
    ]
    private static let commonLength = monthLengths.reduce(0, +)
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
        return Day(
            number: before * Self.commonLength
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
        let days = Self.monthLengths.prefix(monthsBefore).reduce(leapDays, +)
        return first.advanced(by: days)
    }
}
