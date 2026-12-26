import HoursCore

/// Whose titles stand in the list, and of which period.
struct EventsSource: Hashable {
    /// The calendar, or nil for the work.
    let calendar: CalendarID?
    /// The period.
    let period: Period
}
