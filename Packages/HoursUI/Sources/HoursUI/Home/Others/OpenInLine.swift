import HoursCore

/// What is open among what stands in the line of the other calendars.
enum OpenInLine: Hashable {
    /// The titles of the work.
    case work
    /// The titles of a calendar.
    case calendar(CalendarID)
}
