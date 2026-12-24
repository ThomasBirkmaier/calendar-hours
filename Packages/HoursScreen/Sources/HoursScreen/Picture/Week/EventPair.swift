/// The same event of a day in two weeks, or one that only one of them has.
enum EventPair<Event> {
    case both((last: Event, next: Event))
    case last(Event)
    case next(Event)
}

extension EventPair {
    /// Finds the events that belong together in two weeks, by the time that they share.
    ///
    /// Those that do go from the one to the other. All others come or go where they are, because an
    /// event that crosses the day would tell of something that never was.
    ///
    /// - Parameters:
    ///   - last: The events in the last week, the earliest one first.
    ///   - next: The same for the next week.
    ///   - times: Returns the times of an event.
    /// - Returns: All events of both weeks in the order of the day.
    static func pairs(
        _ last: [Event],
        _ next: [Event],
        by times: (Event) -> ClosedRange<Double>,
    ) -> [Self] {
        var pairs: [Self] = []
        var others = ArraySlice(next)
        for event in last {
            let shared = others.indices
                .map { (index: $0, time: Self.shared(times(others[$0]), times(event))) }
                .max { $0.time < $1.time }
            guard let shared, shared.time > 0 else {
                pairs.append(.last(event))
                continue
            }
            pairs += others.prefix(upTo: shared.index).map(Self.next)
            pairs.append(.both((event, others[shared.index])))
            others = others.suffix(from: shared.index + 1)
        }
        return pairs + others.map(Self.next)
    }

    private static func shared(_ one: ClosedRange<Double>, _ other: ClosedRange<Double>) -> Double {
        min(one.upperBound, other.upperBound) - max(one.lowerBound, other.lowerBound)
    }
}
