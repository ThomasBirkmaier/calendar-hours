import HoursCore

/// What the strip writes below its weeks.
struct StripTexts {
    private let dates: DateFormat
    /// The numbers of the days of a month.
    ///
    /// They are written once, because a grid of days needs many of them in each frame.
    private let days: [String]

    /// Creates the texts in the formats of the device.
    init(_ formats: Formats) {
        dates = formats.dates
        // No month has more days than January.
        days = Month(1, of: 1).days.map { formats.dates.number($0.numberInMonth) }
    }

    /// Returns the number of a day in its month.
    func number(of day: Day) -> String { days[day.numberInMonth - 1] }

    /// Returns the date of the Monday of a week, from its longest to its shortest form.
    ///
    /// A Monday that lies in the month before that of its week says so, if there is room.
    func date(of week: Int) -> [String] {
        let monday = Weeks.week(week).days.lowerBound
        let isInMonth = monday.month == Weeks.thursday(of: week).month
        return (isInMonth ? [] : [dates.date(monday)]) + [number(of: monday)]
    }
}
