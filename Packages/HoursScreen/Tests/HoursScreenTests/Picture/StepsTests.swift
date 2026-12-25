import Testing

@testable import HoursScreen

struct StepsTests {
    private let steps = Steps(
        [(0.0, 10.0), (1, 6), (5, 4)].map { Steps.Point(place: $0.0, value: $0.1) }
    )

    @Test
    func `the line goes through its values and straight on beyond them`() {
        for (place, value) in [
            (-0.5, 12.0), (0, 10), (0.5, 8), (1, 6), (3, 5), (5, 4), (7, 3),
        ] {
            #expect(steps.value(at: place) == value)
            #expect(steps.place(of: value) == place)
        }
    }

    @Test
    func `a value of a level part has the first place of it`() {
        let level = Steps(
            [(0.0, 10.0), (1, 10), (5, 4)].map { Steps.Point(place: $0.0, value: $0.1) }
        )
        #expect([12, 10, 7, 4].map(level.place) == [0, 0, 3, 5])
        #expect(level.value(at: 0.5) == 10)
    }
}
