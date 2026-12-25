import HoursCore

/// What the screen has to know of the calendars without a role to make room for them.
struct CalendarSizes: Hashable {
    /// No calendar.
    static let empty = Self(longest: [:], counts: [:])

    /// The hours of the longest week of each, as decimal numbers.
    let longest: [CalendarID: Double]
    /// How many of them have an event in each year.
    let counts: [Int: Int]
}
