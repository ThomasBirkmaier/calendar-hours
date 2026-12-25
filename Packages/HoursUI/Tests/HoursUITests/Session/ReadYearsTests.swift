import Foundation
import HoursCore
import HoursDevice
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("The years that are read while the strip goes far", .timeLimit(.minutes(1)))
struct ReadYearsTests {
    /// How far a year is in seconds.
    private static let year = 365.0 * 86_400

    @Test
    func `the year that the strip leaves for a changed week stays there meanwhile`() async throws {
        let source = OfficeSource()
        let test = try TestSession(source: source, OfficeSource.choose(in:))
        source.createEvent(at: test.clock.now - 3 * Self.year, isReported: false)
        await test.follow { $0.model.reading != nil }
        test.finish(.tap(.hours(.year)))
        for _ in 0..<3 { test.finish(.move(-1)) }
        await test.until { $0.figures(at: $0.restsFrom)?.year.hours.actual.content == "1" }
        // Weeks that have not been read before grow first.
        test.rest()
        _ = try test.ask(.targets)
        let old = test.heightOfDays
        try test.press(test.targets().addition)
        #expect(test.session.figures(at: test.session.restsFrom)?.year.hours.actual.content == "0")
        source.createEvent(at: test.clock.now, isReported: true)
        await test.until { $0.figures(at: $0.restsFrom)?.year.hours.actual.content == "1" }
        #expect(old > 0 && test.heightOfDays == old)
    }

    @Test
    func `a hand that takes the strip on its way finds the hours of every year`() async throws {
        let test = try TestSession(on: Day(14, in: Month(10, of: 2_026)))
        await test.follow()
        _ = try test.ask(.targets)
        try await test.shorten(0)
        test.clock.go(on: 0.8)
        #expect(test.days.contains(Day(1, in: Month(1, of: 2_026))))
        let hand = Hand(on: test, obeys: true)
        for _ in 0..<2 { hand.flick(-1_500, momentum: 0) }
        #expect(test.days.upperBound.month.year == 2_024)
        await test.until { $0.figures(at: test.clock.now)?.year.hours.actual.content != nil }
        test.clock.go(on: 0.5)
        #expect(test.days.upperBound.month.year == 2_024 && test.heightOfDays > 0)
    }
}
