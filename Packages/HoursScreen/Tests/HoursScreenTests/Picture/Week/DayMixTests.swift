import Testing

@testable import HoursScreen

/// The events of a day between two weeks.
struct DayMixTests {
    private func event(_ times: ClosedRange<Double>, hours: Double) -> DayAtRest.Event {
        DayAtRest.Event(times: times, hours: hours, names: [])
    }

    @Test
    func `an event has the part of itself for which there is time beside the others`() {
        let events = DayMix.events(
            [event(9...11, hours: 2), event(12...14, hours: 2)],
            [event(9...15, hours: 6)],
            WeekChange(at: 0.5),
        )
        #expect(events.map(\.times) == [9...13, 13...14])
        #expect(events.map(\.presence) == [1, 0.25] && events.map(\.hours) == [4, 0.5])
    }

    @Test
    func `an event without a time on the clock comes and goes with its week`() {
        // Both of its ends lie in the hour that comes twice when the clocks change.
        let events = [0.0, 0.5]
            .map { DayMix.events([event(3...3, hours: 1)], [], WeekChange(at: $0)) }
        #expect(events[0].map(\.presence) == [1] && events[1].map(\.presence) == [0.5])
        #expect(events.allSatisfy { $0.map(\.times) == [3...3] })
    }
}
