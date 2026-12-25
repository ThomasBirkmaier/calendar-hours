import Testing

@testable import HoursScreen

struct HeldStepsTests {
    private func values(from start: Int, _ steps: ClosedRange<Int>, round: Int) -> [Int] {
        steps.map { HeldSteps.value(from: start, by: $0, round: round, in: 0...1_000) }
    }

    @Test
    func `ten steps are small and the following ones go to round values`() {
        #expect(values(from: 40, 0...10, round: 5) == Array(40...50))
        #expect(values(from: 40, 11...13, round: 5) == [55, 60, 65])
        #expect(values(from: 42, 10...12, round: 5) == [52, 55, 60])
        #expect(values(from: 42, -12 ... -9, round: 5) == [25, 30, 32, 33])
        #expect(values(from: 375, 9...12, round: 10) == [384, 385, 390, 400])
        #expect(values(from: 375, -12 ... -9, round: 10) == [350, 360, 365, 366])
    }

    @Test
    func `no step leads beyond the limits`() {
        #expect(values(from: 998, 0...3, round: 5) == [998, 999, 1_000, 1_000])
        #expect(values(from: 1, -12 ... -1, round: 5).allSatisfy { $0 == 0 })
    }
}
