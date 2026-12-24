import HoursCore
import HoursScreen
import SwiftUI
import Testing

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
        hand = Hand(on: test)
        start = test.week
    }

    @Test(arguments: [-400.0, -31, 17, 250], [-900.0, 0, 640])
    func `a flick rests on a whole week`(way: Double, momentum: Double) {
        hand.flick(way, momentum: momentum)
        #expect(test.week == test.week.rounded())
        #expect(test.week == start + ((way + momentum) / 56).rounded())
        #expect(!test.session.isMoving)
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
        for count in 1...300 {
            hand.flick(280, momentum: 1_120)
            #expect(test.week == start + Double(count * 25))
        }
    }

    @Test
    func `the way back to the middle moves nothing`() {
        hand.flick(280, momentum: 280)
        #expect(hand.scroll.position.x.map(Double.init) == StripScroll.width / 2)
        #expect(test.week == start + 10)
        hand.flick(-280, momentum: -280)
        #expect(test.week == start)
    }

    @Test
    func `a tap goes to the week under the finger`() {
        hand.tap(at: 220 + 2 * 56)
        #expect(test.week == start)
        test.rest()
        #expect(test.week == start + 2)
    }

    @Test
    func `a wheel moves the strip without a touch`() {
        let middle = StripScroll.width / 2
        hand.scroll.change(from: .idle, to: .interacting)
        hand.scroll.move(to: middle + 90)
        #expect(test.week == start + 90 / 56)
        hand.scroll.change(from: .interacting, to: .idle)
        test.rest()
        #expect(test.week == start + 2)
    }

    @Test(.timeLimit(.minutes(1)))
    func `a finger that leaves before the scroll view has noticed it lets go of the strip`() async {
        hand.scroll.follow(.lands(delay: 0))
        hand.scroll.move(to: StripScroll.width / 2 + 20)
        hand.scroll.follow(.leaves(tap: nil))
        #expect(!test.session.isMoving)
        await test.until { $0.isMoving }
        test.rest()
        #expect(test.week == start)
    }

    @Test(.timeLimit(.minutes(1)))
    func `a flick that the scroll view reports late still runs on`() async throws {
        let middle = StripScroll.width / 2
        hand.scroll.follow(.lands(delay: 0))
        hand.scroll.follow(.leaves(tap: nil))
        hand.scroll.change(from: .idle, to: .decelerating)
        try await Task.sleep(for: .milliseconds(200))
        hand.scroll.move(to: middle + 112)
        #expect(test.week == start + 2)
    }
}
