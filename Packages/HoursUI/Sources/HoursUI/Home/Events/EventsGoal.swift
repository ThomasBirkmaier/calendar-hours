import HoursCore

/// What the list of the events of a calendar shows at its top.
struct EventsGoal: Equatable {
    /// The calendar.
    let calendar: CalendarID
    /// The period of its events.
    let period: Period
    /// The week that is read, which the list follows although the same day may be the first one.
    let week: Period
    /// The day at the top, or nil without events.
    let day: Day?

    /// Returns whether both are days of the same events, so that the list can scroll from one to
    /// the other.
    func isBeside(_ other: Self) -> Bool {
        calendar == other.calendar && period == other.period
    }
}
