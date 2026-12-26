/// What an evaluation keeps of a calendar that has no role and is not left out, for the days on
/// which it has a timed event.
struct OtherCalendar: Sendable {
    /// The time on each day that at least one of the events covers.
    let hours: [Day: Duration]
    /// The timed events that touch each day, the earliest one first.
    let events: [Day: [CountedEvent]]

    /// Returns the time that is covered on some days, or nil when none of them holds an event.
    func sum(over days: ClosedRange<Day>) -> Duration? {
        let covered = days.compactMap { hours[$0] }
        return covered.isEmpty ? nil : covered.reduce(.zero, +)
    }
}
