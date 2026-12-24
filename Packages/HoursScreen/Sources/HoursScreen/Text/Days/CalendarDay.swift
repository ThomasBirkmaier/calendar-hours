import Foundation
public import HoursCore

/// The events of an other calendar on one day.
public struct CalendarDay: Hashable, Sendable, Identifiable {
    /// The day.
    public let id: Day
    /// The weekday, such as “Tue”.
    public let weekday: String
    /// The number of the day in its month, such as “13”, or in a year the date, such as “13 Oct”.
    public let date: String
    /// Whether it is today.
    public let isToday: Bool
    /// The events from morning to evening.
    public let events: [EventText]
    /// The sentence that VoiceOver speaks.
    public let spoken: String

    private init(
        _ day: Day,
        in unit: Period.Unit,
        _ events: [CountedEvent],
        _ moment: Moment,
        _ formats: Formats,
    ) {
        let texts = EventText.all(events, on: day, moment.clock, formats)
        id = day
        weekday = day.weekday.shortName
        date =
            unit == .year ? formats.dates.date(day) : formats.dates.number(day.numberInMonth)
        isToday = day == moment.today
        self.events = texts
        spoken = Wording.sentence(formats.dates.spokenWithWeekday(day), texts.map(\.spoken))
    }

    /// Returns the days of a period on which events start.
    ///
    /// An event that has started before the period stands on its first day.
    static func all(
        of events: [CountedEvent],
        in period: Period,
        _ moment: Moment,
        _ formats: Formats,
    ) -> [Self] {
        Dictionary(grouping: events) { event in
            max(moment.clock.day(of: event.time.start), period.days.lowerBound)
        }
        .sorted { $0.key < $1.key }
        .map { Self($0.key, in: period.unit, $0.value, moment, formats) }
    }
}
