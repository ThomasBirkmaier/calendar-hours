import Foundation
import HoursCore

/// An event with its times, such as “Project work, 08:00 – 12:00”.
public struct EventText: Hashable, Sendable, Identifiable {
    private static let halfDay = 43_200.0

    /// The place among the events of the day, because two calendars can hold the same event.
    public let id: Int
    /// The title as the calendar holds it, or what stands for an event without one.
    public let title: String
    /// The start and the end, such as “08:00 – 12:00”, “6:00 – 8:15 PM” or “Mon 22:00 – 02:00”.
    public let times: String
    /// Both by themselves, such as “08:00” and “12:00”, each with the half of its day.
    let start: String
    let end: String
    /// The word that marks a commute, or nil for every other event and when the title says it.
    public let kind: String?
    /// The words that VoiceOver speaks behind a date.
    public let spoken: String

    /// Creates the text for an event on one of the days that it touches.
    private init(
        _ event: CountedEvent,
        at position: Int,
        on day: Day,
        _ clock: DayClock,
        _ formats: Formats,
    ) {
        let nights = clock.day(of: event.time.start).distance(to: clock.day(of: event.time.end))
        // Only within a week, a weekday means a single day.
        let isLong = nights >= Weekday.allCases.count
        let first = Self.time(event.time.start, on: day, clock, formats, isLong: isLong)
        let last = Self.time(event.time.end, on: day, clock, formats, isLong: isLong)
        id = position
        title = event.title.name
        // From one midnight to the next one, both have the same word for another half of the day.
        times =
            event.time.duration < Self.halfDay
            ? TimeFormat.range(first.text, last.text) : Wording.Dates.range(first.text, last.text)
        (start, end) = (first.text, last.text)
        let saysKind = title.caseInsensitiveCompare(Wording.Days.commute) == .orderedSame
        kind = event.isCommute && !saysKind ? Wording.Days.commute : nil
        let words = Wording.Days.spokenEvent(title, first.spoken, last.spoken)
        spoken = kind == nil ? words : Wording.Days.spokenCommute(words)
    }

    /// Returns the texts for events that touch a day, in their order.
    static func all(
        _ events: [CountedEvent],
        on day: Day,
        _ clock: DayClock,
        _ formats: Formats,
    ) -> [Self] {
        events.enumerated()
            .map { position, event in Self(event, at: position, on: day, clock, formats) }
    }

    /// Returns a time of day, which names its own day when that is not the one on show.
    ///
    /// The midnight at the end of a day still belongs to it.
    private static func time(
        _ moment: Date,
        on day: Day,
        _ clock: DayClock,
        _ formats: Formats,
        isLong: Bool,
    ) -> SpokenText {
        let time = formats.times.time(moment, clock: clock)
        guard !clock.interval(of: day).contains(moment) else {
            return SpokenText(time)
        }
        let other = clock.day(of: moment)
        let name = isLong ? formats.dates.date(other) : other.weekday.shortName
        let spokenName = isLong ? formats.dates.spoken(other) : other.weekday.name
        return SpokenText(
            text: Wording.Days.time(time, on: name),
            spoken: Wording.Days.time(time, on: spokenName),
        )
    }
}
