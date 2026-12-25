import HoursCore

extension DayRecord {
    /// Whether the day has a row in the opened week: each weekday, and a day at the weekend when it
    /// holds an event.
    var hasRow: Bool { day.weekday.isWorkingDay || !events.isEmpty }
}
