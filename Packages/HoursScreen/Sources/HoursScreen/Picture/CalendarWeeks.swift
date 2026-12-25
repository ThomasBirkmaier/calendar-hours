import HoursCore

/// The hours of the calendars without a role in all weeks that have been read.
struct CalendarWeeks {
    /// The hours by the numbers of the weeks.
    let weeks: [Int: CalendarHours]
    /// How much room they need.
    let sizes: CalendarSizes

    /// Whether no calendar has an event in any week.
    var isEmpty: Bool { sizes.longest.isEmpty }

    /// Creates the hours of some weeks.
    init(_ numbers: Set<Int>, _ facts: Facts) {
        /// Returns the hours of the calendars with an event in a period, as far as they are known.
        func calendars(in period: Period) -> [CalendarID: Double] {
            facts.summary(of: period).content?.otherCalendars.mapValues { $0 / .hours(1) } ?? [:]
        }
        var ends: [Int: Set<CalendarID>] = [:]
        var years: [Int: Set<CalendarID>] = [:]
        weeks = numbers.reduce(into: [:]) { found, week in
            let days = Weeks.week(week).days
            let touched = [days.lowerBound, days.upperBound]
            let hours = calendars(in: Weeks.week(week))
            for day in touched where years[day.month.year] == nil {
                years[day.month.year] = Set(calendars(in: Period(.year, containing: day)).keys)
            }
            if touched[0].month.year != touched[1].month.year { ends[week] = Set(hours.keys) }
            found[week] = CalendarHours(hours: hours)
        }
        let longest = weeks.values
            .reduce(into: [:]) { longest, week in
                longest.merge(week.hours, uniquingKeysWith: max)
            }
        sizes = CalendarSizes(longest: longest, years: years, ends: ends)
    }
}
