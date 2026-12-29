import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("What the strip does with two fingers or a wheel")
struct StripSwipeTests {
    private let test: TestSession
    private let frames = TestFrames()
    private let clock = WaitClock()
    private let hand: StripHand
    /// The week of today.
    private let start: Double

    init() throws {
        test = try TestSession()
        start = test.week
        let scroll = StripScroll(session: test.session, clock: ContinuousClock())
        hand = StripHand(test.session, moving: scroll, timer: frames, clock: clock)
    }

    @Test(.timeLimit(.minutes(1)))
    func `the strip goes to a week once the trackpad is silent`() async throws {
        hand.follow(.begins)
        for _ in 1...4 { hand.follow(.moves(-20)) }
        // Each week holds the cursor a little, so between two of them it is not quite there.
        #expect(abs(test.week - (start + 80 / 56)) < 0.1)
        try await clock.go(on: .milliseconds(89))
        #expect(!frames.isRunning)
        try await clock.go(on: .milliseconds(1))
        #expect(frames.isRunning)
        frames.run(for: 9)
        #expect(test.week == start + 1)
    }

    @Test(.timeLimit(.minutes(1)))
    func `momentum that comes late still moves the strip`() async throws {
        hand.follow(.begins)
        hand.follow(.moves(-28))
        try await clock.go(on: .milliseconds(90))
        #expect(frames.isRunning)
        hand.follow(.runsOn(-84))
        #expect(!frames.isRunning)
        #expect(abs(test.week - (start + 2)) < 0.001)
    }

    @Test
    func `the momentum of the trackpad moves the strip on`() {
        hand.follow(.begins)
        hand.follow(.moves(-28))
        hand.follow(.runsOn(-28))
        #expect(abs(test.week - (start + 1)) < 0.001)
    }

    @Test(arguments: [(-90.0, 1), (90.0, -1), (-20.0, 0)])
    func `over a year each swipe goes on by one year and does not wait for its momentum`(
        way: Double,
        years: Int,
    ) {
        test.finish(.tap(.hours(.year)))
        let year = test.session.screen.place.period(.year)
        hand.follow(.begins)
        for _ in 1...4 { hand.follow(.moves(way / 4)) }
        #expect(!frames.isRunning)
        // The first part of the momentum says that the fingers have left, and the rest is lost.
        for _ in 1...9 { hand.follow(.runsOn(way / 90)) }
        #expect(frames.isRunning)
        frames.run(for: 9)
        test.rest()
        #expect(test.session.screen.place.period(.year) == year.advanced(by: years))
        #expect(!frames.isRunning)
    }

    @Test
    func `each notch of a wheel goes on by one week, also in a year`() {
        hand.follow(.turns(weeks: 1))
        hand.follow(.turns(weeks: 1))
        test.rest()
        #expect(test.week == start + 2)
        test.session.take(.tap(.hours(.year)))
        hand.follow(.turns(weeks: -1))
        test.rest()
        #expect(test.week == start + 1)
        #expect(test.session.screen.place.unit == .year)
    }
}
