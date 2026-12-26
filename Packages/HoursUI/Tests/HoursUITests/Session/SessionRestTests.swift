import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("When digits roll and pictures jump")
struct SessionRestTests {
    private let test: TestSession
    private let hand: Hand
    private var session: Session { test.session }

    init() throws {
        test = try TestSession()
        hand = Hand(on: test, obeys: true)
    }

    @Test
    func `the digits roll only when the strip hardly moves and no finger is on it`() async {
        #expect(session.isAtRest && session.rolls(at: test.clock.now))
        hand.scroll.follow(.lands(delay: 0, spot: nil))
        #expect(!session.isAtRest && !session.rolls(at: test.clock.now))
        hand.scroll.follow(.leaves(tap: nil))
        hand.flick(56, momentum: 0)
        test.rest()
        await session.waitForRest()
        #expect(session.isAtRest && session.rolls(at: test.clock.now))

        // A step of one week is slow at its end, and a way of many weeks is fast in its middle.
        session.take(.move(-40))
        test.clock.go(on: 0.15)
        #expect(!session.isAtRest && !session.rolls(at: test.clock.now))
        test.rest()
        #expect(session.rolls(at: test.clock.now))
    }

    @Test
    func `the digits stand still while the strip runs by its momentum`() {
        hand.scroll.change(from: .idle, to: .interacting)
        for step in 1...4 {
            test.clock.go(on: 1.0 / 120)
            hand.scroll.move(to: hand.offset + Double(step) * 20)
        }
        hand.scroll.change(from: .interacting, to: .decelerating)
        test.clock.go(on: 1.0 / 120)
        hand.scroll.move(to: hand.offset + 100)
        #expect(!session.isAtRest && !session.rolls(at: test.clock.now))
    }

    @Test
    func `with less motion each step is one jump, and a hand still moves everything evenly`() {
        session.take(.move(-1))
        test.rest()
        #expect(session.jumps == 0)

        test.adapt(reducesMotion: true)
        session.take(.move(1))
        #expect(session.jumps == 1)
        // The same place again changes nothing.
        session.take(.back)
        #expect(session.jumps == 1)

        session.drag(.begins(.down))
        session.drag(.moves(40))
        session.drag(.moves(90))
        #expect(session.jumps == 1)
        session.drag(.ends(speed: 0))
        #expect(session.jumps == 2)
        #expect(session.screen.place.open == .hours(.week))
    }

    @Test
    func `another page of the list is a jump only with less motion`() {
        session.take(.tap(.others(.week)))
        session.turnList()
        #expect(session.jumps == 0)
        test.adapt(reducesMotion: true)
        session.turnList()
        #expect(session.jumps == 1 && session.screen.listPage == 2)
    }

    @Test
    func `a title that opens is no jump, so the list keeps its place`() async throws {
        let club = try await TestSession.club(playing: [1], in: .month)
        club.adapt(reducesMotion: true)
        club.rest()
        let jumps = club.session.jumps
        club.finish(title: "Match")
        #expect(try club.titles().map(\.isOpen) == [true] && club.session.jumps == jumps)
        club.finish(.tap(.hours(.month)))
        #expect(club.session.jumps > jumps)
    }
}
