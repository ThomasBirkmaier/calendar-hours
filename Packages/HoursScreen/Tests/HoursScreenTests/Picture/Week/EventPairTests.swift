import Testing

@testable import HoursScreen

struct EventPairTests {
    /// Returns the places of the events that belong together in the lists of both weeks.
    private func pairs(
        _ last: [ClosedRange<Double>],
        _ next: [ClosedRange<Double>],
    ) -> [[Int?]] {
        EventPair.pairs(Array(last.enumerated()), Array(next.enumerated()), by: \.element)
            .map { pair in
                switch pair {
                case .both(let both): [both.last.offset, both.next.offset]
                case .last(let event): [event.offset, nil]
                case .next(let event): [nil, event.offset]
                }
            }
    }

    @Test
    func `events at about the same time belong together`() {
        #expect(pairs([8...12, 13...17], [9...12, 12.5...16]) == [[0, 0], [1, 1]])
        // The one that shares most of the time counts.
        #expect(pairs([8...12], [7...9, 9.5...12]) == [[nil, 0], [0, 1]])
    }

    @Test
    func `an event without one at its time comes or goes alone`() {
        #expect(pairs([8...12, 20...21], [8...12]) == [[0, 0], [1, nil]])
        // They stand in the order of the day, whichever week has them.
        #expect(pairs([9...10, 20...21], [11...12, 13...14]).map(\.[0]) == [0, nil, nil, 1])
        #expect(pairs([], [8...12]) == [[nil, 0]] && pairs([], []).isEmpty)
        // Events that only touch share no time.
        #expect(pairs([8...12], [12...13]) == [[0, nil], [nil, 0]])
    }

    @Test(arguments: 0..<50)
    func `each event is there once and in its order`(seed: Int) {
        var dice = Dice(seed + 11)
        let days = (0..<2)
            .map { _ -> [ClosedRange<Double>] in
                let count = 2 * Int.random(in: 0...6, using: &dice)
                let times = (0..<count).map { _ in Double.random(in: 0...24, using: &dice) }
                    .sorted()
                return stride(from: 0, to: count, by: 2).map { times[$0]...times[$0 + 1] }
            }
        let pairs = pairs(days[0], days[1])
        #expect(pairs.compactMap(\.[0]) == Array(days[0].indices))
        #expect(pairs.compactMap(\.[1]) == Array(days[1].indices))
    }
}
