import HoursCore

/// What the strip writes below its weeks and months.
///
/// Its figures come from the same facts as those of the pages. Each one is asked for when it is
/// drawn, because only few of all weeks are ever seen.
struct StripTexts {
    private let facts: Facts
    private let formats: Formats
    /// The numbers of the days of a month.
    ///
    /// They are written once, because a grid of days needs many of them in each frame.
    private let days: [String]

    /// Creates the texts for what is known, in the formats of the device.
    init(_ facts: Facts, _ formats: Formats) {
        self.facts = facts
        self.formats = formats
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
        return (isInMonth ? [] : [formats.dates.date(monday)]) + [number(of: monday)]
    }

    /// Returns the hours of a week on its days in a period.
    ///
    /// Only more than 100 hours need the shorter form, without a part of an hour.
    ///
    /// - Parameters:
    ///   - calendar: A calendar without a role, or nil for the work.
    ///   - week: The number of the week.
    ///   - period: The month, or the whole week.
    /// - Returns: The hours from the longest to the shortest form, or nothing when there are none.
    func hours(of calendar: CalendarID?, in week: Int, of period: Period) -> [String] {
        facts.hours(of: calendar, in: Weeks.week(week), of: period).content
            .map { [formats.hours(ofPartOf: period, $0), formats.hours.wholeHours($0)] } ?? []
    }

    /// Returns the hours of a month in its year.
    ///
    /// - Parameters:
    ///   - calendar: A calendar without a role, or nil for the work.
    ///   - month: The month.
    ///   - year: Its year.
    /// - Returns: The hours, or nil as long as they are not known.
    func hours(of calendar: CalendarID?, in month: Period, of year: Period) -> String? {
        facts.hours(of: calendar, in: month, of: year)
            .map { formats.hours(ofPartOf: year, $0) }
            .text
    }

    /// Returns the attendance rate of a month in percent, or nil as long as it is not known.
    func rate(of month: Period) -> String? {
        facts.rate(of: month).map(formats.hours.percent).text
    }
}
