import HoursCore

/// What the screen has to know of the calendars without a role to make room for them.
struct CalendarSizes: Hashable {
    /// No calendar.
    static let empty = Self(longest: [:], counts: [:])

    /// The hours of the longest week of each, as decimal numbers.
    let longest: [CalendarID: Double]
    /// How many of them have an event in each year.
    let counts: [Int: Int]

    /// Returns the hours of the longest week of a calendar, or a few when it has less.
    func hours(of calendar: CalendarID) -> Double {
        max(longest[calendar] ?? 0, Design.Calendar.leastHours)
    }

    /// Returns how many lines the calendars of a year need in the list, which has at least one.
    func lines(in year: Int) -> Double {
        max((Double(counts[year] ?? 0) / Double(Design.List.columns)).rounded(.up), 1)
    }
}
