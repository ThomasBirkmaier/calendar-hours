import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("What the strip does under the hand of a Mac")
struct StripHandTests {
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

    /// Returns a part of the way of the pointer, which came down on the left of the strip.
    private func drag(_ stage: Stage, way: Double, time: Double, left: Double = 100) -> PointerDrag
    {
        PointerDrag(stage: stage, spot: Spot(left: left, top: 80), way: way, time: time)
    }

    /// Returns the glass over the strip now.
    private func runner() -> Runner {
        let scale = test.session.screen.scale(at: test.clock.now)
        return test.session.picture.runner(on: scale, isBent: true)
    }

    /// Presses the pointer, moves it evenly for 0.1 s and lets it go.
    ///
    /// - Parameters:
    ///   - way: How far it goes to the right, in points.
    ///   - rest: How long it stands still before it is let go, in seconds.
    private func pull(_ way: Double, rest: Double = 0) {
        hand.follow(drag(.begins, way: 0, time: 1))
        for step in 1...10 {
            test.clock.go(on: 0.01)
            let time = 1 + Double(step) / 100
            hand.follow(drag(.goesOn, way: way / 10, time: time))
        }
        test.clock.go(on: rest)
        hand.follow(drag(.ends, way: 0, time: 1.1 + rest))
    }

    @Test
    func `the strip follows a pressed pointer`() {
        hand.follow(drag(.begins, way: 0, time: 1))
        hand.follow(drag(.goesOn, way: 28, time: 1.1))
        #expect(abs(test.week - (start - 0.5)) < 0.001)
        hand.follow(drag(.goesOn, way: -84, time: 1.2))
        #expect(abs(test.week - (start + 1)) < 0.001)
    }

    @Test(arguments: [(-30.0, 1.0), (-112.0, 2.0), (20.0, 0.0), (60.0, -1.0)])
    func `a pointer that has come to rest leaves the strip at the nearest week`(
        way: Double,
        weeks: Double,
    ) {
        // The movement before lies partly in the time that counts for the speed.
        pull(way, rest: 0.08)
        frames.run(for: 9)
        #expect(test.week == start + weeks)
        #expect(!frames.isRunning)
    }

    @Test
    func `the speed of the pointer carries the strip on to a whole week`() {
        // 1120 points in a second go on for 381 points, which with the 112 before is 8.8 weeks.
        pull(-112)
        let left = test.week
        #expect(abs(left - (start + 2)) < 0.001)
        frames.run(for: 0.1)
        #expect(test.week > left + 1 && test.week < start + 8)
        frames.run(for: 9)
        #expect(test.week == start + 9)
        #expect(!test.session.hold.isHeld)
    }

    @Test(arguments: [(220.0, 1.0), (100.0, 0.0)])
    func `the glass stands out as long as the pointer is pressed on it, but not beside it`(
        left: Double,
        growth: Double,
    ) {
        #expect(runner().growth == 0)
        hand.follow(drag(.begins, way: 0, time: 1, left: left))
        test.clock.go(on: 0.5)
        #expect(abs(runner().growth - growth) < 0.05)
        hand.follow(drag(.ends, way: 0, time: 1.5, left: left))
        frames.run(for: 1)
        test.rest()
        #expect(runner().growth == 0)
    }

    @Test
    func `in a year the glass goes as far as the pointer and stays there`() {
        test.finish(.tap(.hours(.year)))
        let left = CGRect(runner().rest).midX
        hand.follow(drag(.begins, way: 0, time: 1))
        hand.follow(drag(.goesOn, way: 60, time: 1.1))
        #expect(abs(CGRect(runner().rest).midX - (left + 60)) < 1)
        hand.follow(drag(.ends, way: 0, time: 1.1))
        frames.run(for: 9)
        test.rest()
        // It rests on a whole week, which is 7.5 points wide.
        #expect(abs(CGRect(runner().rest).midX - (left + 60)) < 4)
    }

    @Test
    func `a pointer that comes while the strip glides takes hold of it`() {
        pull(-112)
        frames.run(for: 0.1)
        let seen = test.week
        hand.follow(drag(.begins, way: 0, time: 2))
        #expect(!frames.isRunning)
        #expect(test.week == seen)
        hand.follow(drag(.isLost, way: 0, time: 2.5))
        frames.run(for: 9)
        #expect(test.week == seen.rounded())
    }

    @Test
    func `as long as a pointer holds the strip, no swipe and no wheel moves it`() {
        hand.follow(.begins)
        hand.follow(.moves(-28))
        hand.follow(drag(.begins, way: 0, time: 1))
        let seen = test.week
        for swipe in [Swipe.runsOn(-60), .begins, .moves(-60), .turns(weeks: 3)] {
            hand.follow(swipe)
        }
        #expect(test.week == seen && !frames.isRunning)
        hand.follow(drag(.goesOn, way: -56, time: 1.1))
        #expect(abs(test.week - (seen + 1)) < 0.001)
    }

    @Test
    func `fingers that go on after a pointer take hold of the strip again`() {
        hand.follow(.begins)
        pull(-56, rest: 0.1)
        hand.follow(.runsOn(-280))
        #expect(frames.isRunning, "What is left of the momentum moves nothing")
        hand.follow(.moves(-56))
        #expect(!frames.isRunning)
        #expect(abs(test.week - (start + 2)) < 0.001)
    }

    @Test(arguments: [false, true])
    func `a strip that goes away while it moves is held by nobody`(isPressed: Bool) {
        if isPressed { hand.follow(drag(.begins, way: 0, time: 1)) } else { pull(-112) }
        #expect(test.session.hold.isHeld)
        hand.end()
        #expect(!test.session.hold.isHeld && !frames.isRunning)
    }

    @Test
    func `nothing calls for a hand that is gone`() {
        let calls = TestFrames()
        var guest: StripHand? = StripHand(
            test.session,
            moving: StripScroll(session: test.session, clock: ContinuousClock()),
            timer: calls,
            clock: clock,
        )
        guest?.follow(drag(.begins, way: 0, time: 1))
        guest?.follow(drag(.ends, way: 0, time: 1))
        #expect(calls.isRunning)
        guest = nil
        #expect(!calls.isRunning)
    }

    @Test
    func `a step takes the strip out of its glide`() {
        pull(-112)
        frames.run(for: 0.1)
        test.session.take(.today)
        test.rest()
        frames.run(for: 9)
        #expect(test.week == start)
        pull(-60, rest: 0.1)
        frames.run(for: 9)
        #expect(test.week == start + 1)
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

    @Test
    func `the momentum of the trackpad moves the strip on, but nothing in a year`() {
        hand.follow(.begins)
        hand.follow(.moves(-28))
        hand.follow(.runsOn(-28))
        #expect(abs(test.week - (start + 1)) < 0.001)
        test.session.take(.tap(.hours(.year)))
        test.rest()
        hand.follow(.begins)
        hand.follow(.moves(28))
        let left = test.week
        hand.follow(.runsOn(28))
        #expect(left > start + 2, "The cursor goes with the fingers")
        #expect(test.week == left)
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
