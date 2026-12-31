import HoursCore

/// What the screen has to know of the other calendars to make room for them.
struct CalendarSizes: Hashable {
    /// No calendar.
    static let empty = Self(longest: [:], years: [:], ends: [:], hasWork: false)

    /// The hours of the longest week of each, as decimal numbers.
    let longest: [CalendarID: Double]
    /// Those with an event in each year.
    let years: [Int: Set<CalendarID>]
    /// Those with an event in each week that lies in two years, by the numbers of the weeks.
    let ends: [Int: Set<CalendarID>]
    /// Whether the hours of the work are known, which stand first in the list.
    let hasWork: Bool

    /// Returns the hours of the longest week of a calendar, or a few when it has less.
    func hours(of calendar: CalendarID) -> Double {
        max(longest[calendar] ?? 0, Design.Calendar.leastHours)
    }

    /// Returns how many lines the list needs beside a day, which has at least one.
    ///
    /// It names the work and the calendars with an event in the year. In a week that lies in two
    /// years, those with an event only in its days of the other year come to them, as in
    /// `Evaluation.otherCalendars`.
    func lines(beside day: Day) -> Double {
        let named = years[day.month.year, default: []]
            .union(ends[Weeks.number(of: day), default: []])
        let count = named.count + (hasWork ? 1 : 0)
        return max((Double(count) / Double(Design.List.columns)).rounded(.up), 1)
    }
}
