import HoursCore

/// The words of the event that the person reads in the days of the week, where these always stand.
struct SpokenEvent: Hashable {
    /// The day in whose row it stands.
    let day: Day
    /// The words that VoiceOver speaks, which are those among the events of the day.
    let spoken: String

    /// Creates the words, or nil when no event is read or a change in the calendars has taken it
    /// away.
    ///
    /// - Parameters:
    ///   - event: The event, or nil.
    ///   - calendar: The other calendar whose events the days show, or nil for those of the work.
    ///   - facts: What is known.
    ///   - formats: How the device writes times.
    init?(
        _ event: DayEvent?,
        of calendar: CalendarID?,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        guard let event, let events = facts.events(of: calendar, on: event.day).content,
            events.indices.contains(event.position)
        else { return nil }
        day = event.day
        spoken =
            EventText.all(events, on: day, facts.moment.clock, formats)[event.position].spoken
    }
}
