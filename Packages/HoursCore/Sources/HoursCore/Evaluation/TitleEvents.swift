import Foundation

/// What an evaluation keeps of a title in one calendar, or in all work calendars together.
struct TitleEvents: Sendable {
    /// What all spellings of the title mean.
    let meaning: TitleMeaning
    /// What decides about the place of the title in the alphabet: its text without capital letters
    /// and accents, and then the text itself in each of its spellings.
    let place: [String]
    /// The time on each day that at least one of the events covers.
    let hours: [Day: Duration]
    /// The events with the title, each one once and the earliest one first.
    let events: [CountedEvent]

    /// Returns the hours of the title on some days with the events that touch them.
    ///
    /// - Parameters:
    ///   - days: The days.
    ///   - whole: The time from the start of the first of these days to the end of the last one.
    /// - Returns: The hours, or nil when none of the events touches these days.
    func hours(on days: ClosedRange<Day>, _ whole: DateInterval) -> TitleHours? {
        let touching = events.filter { event in
            event.time.start < whole.end
                && (event.time.start >= whole.start || event.time.end > whole.start)
        }
        guard let first = touching.lazy.map(\.title.text).min() else { return nil }
        return TitleHours(
            title: EventTitle(first),
            hours: hours.reduce(.zero) { days.contains($1.key) ? $0 + $1.value : $0 },
            events: touching,
            meaning: meaning,
        )
    }
}
