import Foundation
public import HoursCore

/// The events of an other calendar on one day.
public struct CalendarDay: Hashable, Sendable, Identifiable {
    /// The day.
    public let id: Day
    /// The date, such as “Tue 13 Oct”.
    public let name: String
    /// The events from morning to evening.
    public let events: [EventText]
    /// The sentence that VoiceOver speaks.
    public let spoken: String

    private init(_ day: Day, _ events: [CountedEvent], _ clock: DayClock, _ formats: Formats) {
        let texts = EventText.all(events, on: day, clock, formats)
        id = day
        name = formats.dates.dateWithWeekday(day)
        self.events = texts
        spoken = Wording.sentence(formats.dates.spokenWithWeekday(day), texts.map(\.spoken))
    }

    /// Returns the days of a period on which events start.
    ///
    /// An event that has started before the period stands on its first day.
    static func all(
        of events: [CountedEvent],
        in period: Period,
        _ clock: DayClock,
        _ formats: Formats,
    ) -> [Self] {
        Dictionary(grouping: events) { event in
            max(clock.day(of: event.time.start), period.days.lowerBound)
        }
        .sorted { $0.key < $1.key }
        .map { Self($0.key, $0.value, clock, formats) }
    }
}
