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
        // Those behind the last pair that only one of the weeks has.
        var single: [(start: Double, event: Self)] = []
        var others = ArraySlice(next)
        for event in last {
            let shared = others.indices
                .map { (index: $0, time: Self.shared(times(others[$0]), times(event))) }
                .max { $0.time < $1.time }
            guard let shared, shared.time > 0 else {
                single.append((times(event).lowerBound, .last(event)))
                continue
            }
            single += others.prefix(upTo: shared.index).map { (times($0).lowerBound, .next($0)) }
            pairs += single.sorted { $0.start < $1.start }.map(\.event)
            pairs.append(.both((event, others[shared.index])))
            single = []
            others = others.suffix(from: shared.index + 1)
        }
        single += others.map { (times($0).lowerBound, .next($0)) }
        return pairs + single.sorted { $0.start < $1.start }.map(\.event)
    }

    private static func shared(_ one: ClosedRange<Double>, _ other: ClosedRange<Double>) -> Double {
        min(one.upperBound, other.upperBound) - max(one.lowerBound, other.lowerBound)
    }
}
