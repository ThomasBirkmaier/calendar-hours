import Testing

@testable import HoursScreen

struct StepsTests {
    private let steps = Steps([10, 6, 5])

    @Test
    func `the line goes through its values and straight on beyond them`() {
        let known = [(-0.5, 12.0), (0, 10), (0.5, 8), (1, 6), (1.5, 5.5), (2, 5), (3, 4)]
        for (place, value) in known {
            #expect(steps.value(at: place) == value)
            #expect(steps.place(of: value) == place)
        }
    }
}
