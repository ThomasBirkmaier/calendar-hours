import Testing

@testable import HoursScreen

struct HeldStepsTests {
    private func values(from start: Int, _ steps: ClosedRange<Int>) -> [Int] {
        steps.map { HeldSteps.value(from: start, by: $0, in: 0...100) }
    }

    @Test
    func `the first steps are small and the following ones go from five to five`() {
        #expect(values(from: 40, 0...8) == [40, 41, 42, 43, 44, 45, 50, 55, 60])
        #expect(values(from: 42, 0...8) == [42, 43, 44, 45, 46, 47, 50, 55, 60])
        #expect(values(from: 42, -8...0) == [25, 30, 35, 37, 38, 39, 40, 41, 42])
    }

    @Test
    func `no step leads beyond the limits`() {
        #expect(values(from: 97, 0...7) == [97, 98, 99, 100, 100, 100, 100, 100])
        #expect(values(from: 1, -7...0) == [0, 0, 0, 0, 0, 0, 0, 1])
    }
}
