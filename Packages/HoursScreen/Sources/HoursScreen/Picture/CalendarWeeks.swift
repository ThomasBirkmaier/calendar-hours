import HoursCore

/// The hours of the calendars without a role in all weeks that have been read.
struct CalendarWeeks {
    /// The hours of each calendar with an event, as decimal numbers, by the numbers of the weeks.
    private let weeks: [Int: [CalendarID: Double]]

    /// Whether no calendar has an event in any week.
    var isEmpty: Bool { weeks.values.allSatisfy(\.isEmpty) }

    /// How much room they need.
    ///
    /// A week that lies in two years counts in both.
    var sizes: CalendarSizes {
        var longest: [CalendarID: Double] = [:]
        var years: [Int: Set<CalendarID>] = [:]
        for (week, hours) in weeks {
            longest.merge(hours, uniquingKeysWith: max)
            let days = Weeks.week(week).days
            for year in [days.lowerBound, days.upperBound].map(\.month.year) {
                years[year, default: []].formUnion(hours.keys)
            }
        }
        return CalendarSizes(longest: longest, counts: years.mapValues(\.count))
    }

    /// Creates the hours of some weeks.
    init(_ numbers: Set<Int>, _ facts: Facts) {
        weeks = numbers.reduce(into: [:]) { found, week in
            let summary = facts.summary(of: Weeks.week(week)).content
            found[week] = summary?.otherCalendars.mapValues { $0 / .hours(1) }
        }
    }

    /// Returns the hours that a week has while one calendar is seen or gives way to another.
    ///
    /// They are those of the first one from the start, however far it has come.
    func hours(of week: Int, in mix: CalendarMix) -> Double {
        guard let hours = weeks[week], mix.whole > 0 else { return 0 }
        return mix.parts.reduce(0) { $0 + $1.value * hours[$1.key, default: 0] } / mix.whole
    }
}
