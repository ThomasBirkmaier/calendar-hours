import Foundation
public import HoursCore

/// The events of a title on one day.
///
/// A title can have hundreds of them in a year, so the texts are made only when a view asks for
/// them, for the rows that are seen.
public struct CalendarDay: Hashable, Sendable, Identifiable {
    /// The day.
    public let id: Day
    /// Whether it is today.
    public let isToday: Bool
    private let unit: Period.Unit
    private let counted: [CountedEvent]
    private let clock: DayClock
    private let formats: Formats

    /// The whole date, such as “Tue 13 Oct”, for the list of large texts.
    public var name: String { formats.dates.dateWithWeekday(id) }
    /// The weekday, such as “Tue”.
    public var weekday: String { id.weekday.shortName }
    /// The number of the day in its month, such as “13”, or in a year the date, such as “13 Oct”.
    public var date: String {
        unit == .year ? formats.dates.date(id) : formats.dates.number(id.numberInMonth)
    }
    /// How many events there are, known without making their texts.
    public var count: Int { counted.count }
    /// The events from morning to evening.
    public var events: [EventText] { EventText.all(counted, on: id, clock, formats) }
    /// The sentence that VoiceOver speaks.
    public var spoken: String {
        Wording.sentence(formats.dates.spokenWithWeekday(id), events.map(\.spoken))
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
        .map { day, events in
            Self(
                id: day,
                isToday: day == moment.today,
                unit: period.unit,
                counted: events,
                clock: moment.clock,
                formats: formats,
            )
        }
    }
}
