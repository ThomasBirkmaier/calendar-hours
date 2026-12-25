import Foundation
import HoursCore

/// Time without a break: one event, or several that touch or overlap each other.
struct EventBlock: Hashable {
    /// From when to when, as a clock on the wall shows it, in hours since midnight.
    let times: ClosedRange<Double>
    /// How many hours it lasts, which on a day on which the clocks change is not what lies between
    /// the two times.
    let hours: Double
    /// The title of the first event.
    let title: String
    /// The number of the others behind it, such as “ +2”, or nothing for a single event.
    let more: String

    /// The title in ever shorter forms: whole, and up to its first word that says something.
    ///
    /// Of several events each form has the number of the others, and stands alone where this has no
    /// room.
    var names: [[String]] {
        Self.shortened(title).map { more.isEmpty ? [$0] : [$0 + more, $0] }
    }
}

extension EventBlock {
    /// The time of a block with the title of its first event and the number of the others.
    private struct Part {
        let time: DateInterval
        let title: String
        let others: Int
    }

    /// Returns the blocks of a day, the earliest one first, from events in their order.
    ///
    /// Time that several events cover counts once. So two blocks never share a part of the day,
    /// also not the hour that comes twice when the clocks change.
    static func all(
        _ events: [CountedEvent],
        on day: Day,
        _ clock: DayClock,
        _ formats: Formats,
    ) -> [Self] {
        guard !events.isEmpty else { return [] }
        let hours = clock.interval(of: day)
        var parts: [Part] = []
        for event in events {
            // An event without a duration is in the day, but it is no time.
            guard let time = event.time.intersection(with: hours), time.duration > 0 else {
                continue
            }
            if let last = parts.last, time.start <= last.time.end {
                let both = DateInterval(
                    start: last.time.start,
                    end: max(last.time.end, time.end),
                )
                parts[parts.count - 1] =
                    Part(time: both, title: last.title, others: last.others + 1)
            } else {
                parts.append(Part(time: time, title: line(event.title.name), others: 0))
            }
        }
        return parts.reduce(into: []) { blocks, part in
            let times = clock.hours(of: part.time, within: hours)
            let first = max(times.lowerBound, blocks.last?.times.upperBound ?? 0)
            blocks.append(
                Self(
                    times: first...max(first, times.upperBound),
                    hours: part.time.duration / DayClock.hour,
                    title: part.title,
                    more: part.others > 0
                        ? " " + Wording.more(formats.dates.number(part.others)) : "",
                )
            )
        }
    }

    /// Returns a title with a single space between two words, whatever stands there.
    static func line(_ title: String) -> String {
        title.split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    /// Returns a title and, when it has several words, the beginning up to the first one that says
    /// something.
    static func shortened(_ title: String) -> [String] {
        let words = title.split(whereSeparator: \.isWhitespace)
        let end = words.firstIndex { $0.count >= Design.DayTime.shortestWord } ?? words.count
        return [words.count, min(end + 1, words.count)]
            .map { words.prefix($0).joined(separator: " ") }
            .reduce(into: []) { forms, form in if form != forms.last { forms.append(form) } }
    }
}
