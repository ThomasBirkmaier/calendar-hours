/// What an evaluation keeps of a calendar without a role, for the days on which it has a timed
/// event.
struct OtherCalendar: Sendable {
    /// The time on each day that at least one of the events covers.
    let hours: [Day: Duration]
    /// The timed events that touch each day, the earliest one first.
    let events: [Day: [CountedEvent]]
}
