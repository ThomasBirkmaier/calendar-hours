import Foundation
import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("How the days on the strip grow with a new reading", .timeLimit(.minutes(1)))
struct GrowingDaysTests {
    private let source = OfficeSource()
    private let test: TestSession

    init() throws {
        test = try TestSession(source: source, OfficeSource.choose(in:))
        source.createEvent(at: test.clock.now, isReported: false)
    }

    /// Creates another event of today and waits for the figures that count it.
    private func createEvent(in hours: Double) async throws {
        let known = try test.figures().week
        source.createEvent(at: test.clock.now + hours * 3_600, isReported: true)
        await test.until { $0.figures(at: $0.restsFrom)?.week != known }
    }

    @Test
    func `the first ones stand there at once`() async {
        await test.follow { $0.hasColumns }
        let first = test.heightOfDays
        test.rest()
        #expect(first > 0 && abs(test.heightOfDays - first) < 0.01)
    }

    @Test
    func `a new event lets its day grow from what is seen of it, also on the way`() async throws {
        await test.follow()
        let old = test.heightOfDays
        try await createEvent(in: 2)
        #expect(old > 0 && abs(test.heightOfDays - old) < 0.01)
        test.clock.go(on: 0.1)
        let middle = test.heightOfDays
        try await createEvent(in: 4)
        #expect(middle > old + 1 && abs(test.heightOfDays - middle) < 0.01)
        test.rest()
        #expect(test.heightOfDays > middle + 1)
    }
}
