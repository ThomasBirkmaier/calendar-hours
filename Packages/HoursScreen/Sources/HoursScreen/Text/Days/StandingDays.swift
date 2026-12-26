import HoursCore

/// The days of the week where they always stand and not only when they are open.
struct StandingDays: Hashable {
    /// The calendar whose events they show in place of those of the work, or nil.
    let calendar: CalendarID?
}
