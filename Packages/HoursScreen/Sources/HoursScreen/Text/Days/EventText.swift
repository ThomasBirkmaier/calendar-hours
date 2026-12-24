import Foundation
import HoursCore

/// An event with its times, such as “Project work, 8:00 – 12:00”.
public struct EventText: Hashable, Sendable {
    /// The title as the calendar holds it.
    public let title: String
    /// The start and the end, such as “8:00 – 12:00” or “Mon 22:00 – 2:00”.
    public let times: String
    /// The word that marks a commute, or nil for every other event and when the title says it.
    public let kind: String?
    /// The words that VoiceOver speaks behind a date.
    public let spoken: String

    /// Creates the text for an event on one of the days that it touches.
    init(_ event: CountedEvent, on day: Day, _ clock: DayClock, _ formats: Formats) {
        let (first, last) = (clock.day(of: event.time.start), clock.day(of: event.time.end))
        // Only within a week, a weekday means a single day.
        let isLong = first.distance(to: last) >= Weekday.allCases.count
        let start = Self.time(event.time.start, on: day, clock, formats, isLong: isLong)
        let end = Self.time(event.time.end, on: day, clock, formats, isLong: isLong)
        let isUntitled = event.title.text.allSatisfy(\.isWhitespace)
        title = isUntitled ? Wording.Days.noTitle : event.title.text
        times = Wording.Dates.range(start.text, end.text)
        let saysKind = title.caseInsensitiveCompare(Wording.Days.commute) == .orderedSame
        kind = event.isCommute && !saysKind ? Wording.Days.commute : nil
        let words = Wording.Days.spokenEvent(title, start.spoken, end.spoken)
        spoken = kind == nil ? words : Wording.Days.spokenCommute(words)
    }

    /// Returns the texts for the work events and commutes of a day, from morning to evening.
    static func all(on record: DayRecord, _ clock: DayClock, _ formats: Formats) -> [Self] {
        record.events.map { Self($0, on: record.day, clock, formats) }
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
            return SpokenText(text: time, spoken: time)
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
