import Foundation
import HoursCore
import Testing

@Suite("Covered time")
struct CoveredTimeTests {
    private let day = DateInterval(
        start: .init(timeIntervalSinceReferenceDate: 0),
        duration: 86_400,
    )

    @Test
    func `overlapping intervals count once`() {
        let intervals = [interval(from: 11, to: 13), interval(from: 9, to: 12)]
        #expect(CoveredTime.seconds(of: intervals, in: day) == 4 * 3_600)
    }

    @Test
    func `the part outside the bounds does not count`() {
        #expect(CoveredTime.seconds(of: [interval(from: -2, to: 2)], in: day) == 2 * 3_600)
    }

    @Test
    func `an interval inside another one adds nothing`() {
        let intervals = [interval(from: 9, to: 12), interval(from: 10, to: 11)]
        #expect(CoveredTime.seconds(of: intervals, in: day) == 3 * 3_600)
    }

    private func interval(from start: Double, to end: Double) -> DateInterval {
        DateInterval(start: day.start + start * 3_600, end: day.start + end * 3_600)
    }
}
