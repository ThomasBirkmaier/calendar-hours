import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("What a click on the strip does")
struct StripClickTests {
    /// The middle of the week that lies two weeks after the one in the middle.
    private static let twoWeeksOn = 332.0

    private let test: TestSession
    private let frames = TestFrames()
    private let hand: StripHand
    /// The week of today.
    private let start: Double

    init() throws {
        test = try TestSession()
        start = test.week
        let scroll = StripScroll(session: test.session, clock: ContinuousClock())
        hand = StripHand(test.session, moving: scroll, timer: frames, clock: WaitClock())
    }

    /// Clicks and waits until everything rests.
    private func click() {
        hand.click(at: Spot(left: Self.twoWeeksOn, top: 60), time: 1)
        frames.run(for: 9)
        test.rest()
    }

    /// Lets a pointer throw the strip to the right by about seven weeks.
    private func fling() {
        for (step, stage) in [Stage.begins, .goesOn, .goesOn, .ends].enumerated() {
            let time = 1 + Double(step) / 50
            let way = stage == .goesOn ? -28.0 : 0
            hand.follow(
                PointerDrag(stage: stage, spot: Spot(left: 100, top: 80), way: way, time: time)
            )
        }
    }

    @Test
    func `a click on the strip at rest goes to the week under it`() {
        click()
        #expect(test.week == start + 2)
        #expect(!test.session.hold.isHeld)
    }

    @Test
    func `a click while the strip glides only stops it`() {
        fling()
        frames.run(for: 0.2)
        let seen = test.week
        #expect(seen > start + 2.5)
        click()
        #expect(abs(test.week - seen) <= 0.5 && test.week == test.week.rounded())
        fling()
        frames.run(for: 9)
        #expect(test.week > seen + 5, "Without a click it goes further")
    }

    @Test
    func `a click while a step leads the strip on only stops it`() {
        test.session.take(.move(20))
        test.clock.go(on: 0.1)
        let seen = test.week
        #expect(seen > start && seen < start + 19)
        click()
        #expect(abs(test.week - seen) <= 0.5 && test.week == test.week.rounded())
    }

    @Test
    func `a click ends the momentum of a trackpad that still comes`() {
        hand.follow(.begins)
        hand.follow(.moves(-112))
        hand.follow(.runsOn(-60))
        let seen = test.week
        hand.click(at: Spot(left: Self.twoWeeksOn, top: 60), time: 1)
        hand.follow(.runsOn(-280))
        #expect(abs(test.week - seen) <= 0.5)
        frames.run(for: 9)
        #expect(abs(test.week - seen) <= 0.5)
    }

    @Test
    func `a click counts again once a wheel has led to its week`() {
        hand.follow(.turns(weeks: 2))
        test.rest()
        click()
        #expect(test.week == start + 4)
    }

    @Test
    func `a click counts again after two fingers have zoomed`() {
        test.session.pinch(.begins)
        test.session.pinch(.moves(0.9))
        test.session.pinch(.ends)
        test.rest()
        #expect(test.session.screen.place.unit == .week)
        click()
        #expect(test.week == start + 2)
    }
}
