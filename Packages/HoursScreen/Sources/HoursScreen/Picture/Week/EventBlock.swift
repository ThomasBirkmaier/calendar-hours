import Foundation
import HoursCore

/// Time without a break: one event, or several that touch or overlap each other.
struct EventBlock: Hashable {
    /// How long the last word of a short name is at least.
    ///
    /// A name such as “The” or “1:1” would say nothing.
    private static let shortestWord = 4

    /// From when to when, as a clock on the wall shows it, in hours since midnight.
    let times: ClosedRange<Double>
    /// How many hours it lasts, which on a day on which the clocks change is not what lies between
    /// the two times.
    let hours: Double
    /// The name in ever shorter forms: the title of the first event with the number of the others,
    /// and the same with the first word of the title.
    let names: [String]
}

extension EventBlock {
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
        var parts: [(time: DateInterval, events: [CountedEvent])] = []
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
                parts[parts.count - 1] = (both, last.events + [event])
            } else {
                parts.append((time, [event]))
            }
        }
        return parts.reduce(into: []) { blocks, part in
            let start = clock.hour(at: part.time.start)
            let end = part.time.end == hours.end ? DayClock.midnight : clock.hour(at: part.time.end)
            let first = max(start, blocks.last?.times.upperBound ?? 0)
            blocks.append(
                Self(
                    times: first...max(first, end),
                    hours: part.time.duration / DayClock.hour,
                    names: names(of: part.events, formats),
                )
            )
        }
    }

    private static func names(of events: [CountedEvent], _ formats: Formats) -> [String] {
        let others = events.count - 1
        let more = others > 0 ? [Wording.more(formats.dates.number(others))] : []
        return events.prefix(1)
            .flatMap { shortened($0.title.name) }
            .map { ([$0] + more).joined(separator: " ") }
    }

    /// Returns a title and, when it has several words, the beginning up to the first one that says
    /// something.
    static func shortened(_ title: String) -> [String] {
        let words = title.split(whereSeparator: \.isWhitespace)
        let end = words.firstIndex { $0.count >= shortestWord } ?? words.count
        return [words.count, min(end + 1, words.count)]
            .map { words.prefix($0).joined(separator: " ") }
            .reduce(into: []) { forms, form in if form != forms.last { forms.append(form) } }
    }
}
