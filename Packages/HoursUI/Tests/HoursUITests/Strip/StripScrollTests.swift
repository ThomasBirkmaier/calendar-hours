import HoursCore
import SwiftUI
import Testing

@testable import HoursScreen
@testable import HoursUI

@MainActor
@Suite("What the strip does under a finger")
struct StripScrollTests {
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
    func `the strip begins in the middle of its scroll view and at the week of today`() {
        #expect(hand.offset == StripScroll.width / 2)
        #expect(test.week == start)
    }

    @Test
    func `a scroll view that begins at its end moves the weeks no further than the wheel`() {
        let wheel = Hand(on: test, obeys: false)
        wheel.turnWheel(112)
        test.rest()
        #expect(test.week == start + 2)
        #expect(wheel.offset == StripScroll.width / 2)
    }

    @Test
    func `a finger that comes before the scroll view is in the middle moves no weeks by that`() {
        let early = Hand(on: test, obeys: false)
        early.scroll.follow(.lands(delay: 0, spot: nil))
        early.obey()
        #expect(test.week == start)
        early.flick(-112, momentum: 0)
        test.rest()
        #expect(test.week == start - 2)
    }

    @Test(arguments: [-400.0, -31, 17, 250], [-900.0, 0, 640])
    func `a flick rests on a whole week`(way: Double, momentum: Double) {
        hand.flick(way, momentum: momentum)
        let landed = test.week
        #expect(landed == landed.rounded())
        #expect(landed == start + ((way + momentum) / 56).rounded())
        test.rest()
        #expect(test.week == landed)
    }

    @Test
    func `a finger stops the running strip at once and opens nothing`() {
        let stopped = hand.flickAndStop(-200, momentum: -700)
        #expect(stopped < start - 200 / 56 && stopped > start - 900 / 56)
        test.rest()
        #expect(test.week == stopped.rounded())
        #expect(test.session.screen.place.open == nil)
    }

    @Test
    func `many flicks in one direction find no end and never jump`() {
        for count in 1...400 {
            hand.flick(280, momentum: 1_120)
            #expect(test.week == start + Double(count * 25))
        }
    }

    @Test
    func `the way back to the middle moves nothing`() {
        hand.flick(280, momentum: 280)
        #expect(hand.offset == StripScroll.width / 2)
        #expect(test.week == start + 10)
        hand.flick(-280, momentum: -280)
        #expect(hand.offset == StripScroll.width / 2)
        #expect(test.week == start)
    }

    @Test
    func `two fingers on both sides of the edge of the strip only zoom`() {
        hand.scroll.follow(.lands(delay: 0, spot: nil))
        test.session.pinch(.begins)
        test.session.drag(.begins(.down))
        test.session.pinch(.moves(0.1))
        test.session.drag(.moves(120))
        test.session.pinch(.ends)
        test.session.drag(.ends(speed: 0))
        hand.scroll.follow(.leaves(tap: nil))
        test.rest()
        #expect(test.week == start)
        #expect(test.session.screen.place.unit == .year)
        #expect(test.session.screen.place.open == .hours(.year))
    }

    @Test
    func `a tap goes to the week under the finger`() {
        hand.tap(at: 220 + 2 * 56)
        #expect(test.week == start)
        test.rest()
        #expect(test.week == start + 2)
    }

    @Test
    func `the glass grows only under a finger that comes down on it`() {
        func grasp() -> Double { test.session.screen.pose(at: test.clock.now).grasp }
        hand.scroll.follow(.lands(delay: 0, spot: Spot(left: 220, top: 60)))
        test.rest()
        #expect(grasp() == 1)
        hand.scroll.follow(.leaves(tap: nil))
        test.rest()
        #expect(grasp() == 0)
        hand.scroll.follow(.lands(delay: 0, spot: Spot(left: 100, top: 60)))
        test.rest()
        #expect(grasp() == 0)
        hand.scroll.follow(.leaves(tap: nil))
        hand.scroll.change(from: .idle, to: .interacting)
        test.rest()
        #expect(grasp() == 0)
    }

    @Test
    func `a wheel moves the strip without a touch`() {
        hand.turnWheel(90)
        // Each week holds the strip a little, so it is seen near the way of the wheel.
        #expect(abs(test.week - start - 90 / 56) < 0.1)
        test.rest()
        #expect(test.week == start + 2)
    }

    @Test(.timeLimit(.minutes(1)))
    func `a finger that leaves before the scroll view has noticed it lets go of the strip`()
        async throws
    {
        hand.scroll.follow(.lands(delay: 0, spot: nil))
        hand.scroll.move(to: hand.offset + 20)
        hand.scroll.follow(.leaves(tap: nil))
        try await hand.clock.go(on: .milliseconds(99))
        test.rest()
        #expect(test.week != start)
        let held = test.clock.now
        try await hand.clock.go(on: .milliseconds(1))
        await test.until { $0.restsFrom > held }
        test.rest()
        #expect(test.week == start)
    }

    @Test(.timeLimit(.minutes(1)))
    func `a flick that the scroll view reports late still runs on`() async throws {
        hand.scroll.follow(.lands(delay: 0, spot: nil))
        hand.scroll.follow(.leaves(tap: nil))
        try await hand.clock.go(on: .milliseconds(99))
        hand.scroll.change(from: .idle, to: .decelerating)
        try await hand.clock.go(on: .milliseconds(1))
        hand.scroll.move(to: hand.offset + 112)
        #expect(test.week == start + 2)
    }

    @Test(.timeLimit(.minutes(1)))
    func `the end of one finger does not end the flick of the next`() async throws {
        hand.scroll.follow(.lands(delay: 0, spot: nil))
        hand.scroll.follow(.leaves(tap: nil))
        try await hand.clock.go(on: .milliseconds(70))
        hand.scroll.follow(.lands(delay: 0, spot: nil))
        hand.scroll.follow(.leaves(tap: nil))
        try await hand.clock.go(on: .milliseconds(50))
        hand.scroll.move(to: hand.offset + 112)
        #expect(test.week == start + 2)
    }
}
