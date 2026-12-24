import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("Which clicks go to a week")
struct StripClickTests {
    /// The middle of the week that lies two weeks after the one in the middle.
    private static let twoWeeksOn = 332.0

    private let test: TestSession
    private let hand: Hand
    /// The week of today.
    private let start: Double

    init() throws {
        test = try TestSession()
        start = test.week
        hand = Hand(on: test, obeys: true)
    }

    @Test
    func `a click on the strip at rest goes to the week under it`() {
        hand.click(at: Self.twoWeeksOn)
        test.rest()
        #expect(test.week == start + 2)
    }

    @Test
    func `a click while a trackpad lets the strip run goes nowhere`() {
        let seen = hand.swipeAndClick(140, momentum: 420, at: Self.twoWeeksOn)
        #expect(seen > start + 2.5 && seen < start + 10)
        test.rest()
        #expect(test.week == start + 10)
    }

    @Test(arguments: [(0.1, 0.0), (0.4, 2.0)])
    func `a click counts again a moment after a wheel`(seconds: Double, weeks: Double) {
        hand.turnWheel(112)
        test.clock.go(on: seconds)
        hand.click(at: Self.twoWeeksOn)
        test.rest()
        #expect(test.week == start + 2 + weeks)
    }

    @Test
    func `a click counts again after two fingers have zoomed`() {
        test.session.pinch(.begins)
        test.session.pinch(.moves(0.9))
        test.session.pinch(.ends)
        test.rest()
        #expect(test.session.screen.place.unit == .week)
        hand.click(at: Self.twoWeeksOn)
        test.rest()
        #expect(test.week == start + 2)
    }
}
