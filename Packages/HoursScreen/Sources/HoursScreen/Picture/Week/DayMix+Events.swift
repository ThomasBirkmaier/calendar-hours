import HoursCore

extension DayMix {
    /// Returns the events of a day in both weeks, in their order.
    static func events(
        _ last: [DayAtRest.Event],
        _ next: [DayAtRest.Event],
        _ change: WeekChange,
    ) -> [Event] {
        let pairs = EventPair.pairs(last, next, by: \.times)
        let ways: [ClosedRange<Double>?] = pairs.map { pair in
            if case .both(let both) = pair {
                both.last.times.mixed(with: both.next.times, change.part)
            } else {
                nil
            }
        }
        return pairs.indices.compactMap { index in
            switch pairs[index] {
            case .both(let both):
                Event(
                    hours: both.last.hours.mixed(with: both.next.hours, change.part),
                    times: both.last.times.mixed(with: both.next.times, change.part),
                    presence: 1,
                    seen: 1,
                    names: change.seen(both.last.name, both.next.name),
                )
            case .last(let event):
                Self.event(event, 1 - change.part, seen: change.last, in: free(index, ways))
            case .next(let event):
                Self.event(event, change.part, seen: change.next, in: free(index, ways))
            }
        }
    }

    /// Returns an event that only one of the weeks has, whose name comes and goes with it, or nil
    /// when nothing at all is left of it.
    ///
    /// The less of its time is free, the less there is of it.
    private static func event(
        _ event: DayAtRest.Event,
        _ part: Double,
        seen: Double,
        in free: ClosedRange<Double>,
    ) -> Event? {
        let times = event.times.clamped(to: free)
        // On a clock, an event in the hour that comes twice can take no time.
        let rest = event.times.length > 0 ? times.length / event.times.length : 1
        guard part * rest > 0 else { return nil }
        return Event(
            hours: event.hours * part * rest,
            times: times,
            presence: part * rest,
            seen: seen * rest,
            names: [event.name].compactMap(\.self).map { WeekChange.Seen(value: $0, part: 1) },
        )
    }

    /// Returns the time beside an event that no other one takes on its way from week to week.
    ///
    /// Those that go this way are seen all the time, so the others make room for them.
    private static func free(
        _ index: Int,
        _ ways: [ClosedRange<Double>?],
    ) -> ClosedRange<Double> {
        let start = ways[..<index].lazy.compactMap(\.self).last?.upperBound ?? 0
        let end = ways[index...].lazy.compactMap(\.self).first?.lowerBound ?? DayClock.midnight
        return start...max(end, start)
    }
}
