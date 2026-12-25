import Foundation
import HoursScreen
import SwiftUI

@testable import HoursUI

/// A finger on the strip, with everything that the system reports of it, in its order.
///
/// The order is the one of the simulator and of an iPhone. The scroll view under the finger has
/// ends, and it goes back to its middle only when it is told to.
@MainActor
final class Hand {
    private static let steps = 8
    /// How far below the upper edge of the strip it taps.
    private static let depth = 60.0

    let test: TestSession
    let scroll: StripScroll
    /// Measures how long the strip waits for its scroll view.
    let clock = WaitClock()

    /// Where the scroll view is.
    private(set) var offset = 0.0

    /// Creates a finger over a strip that has just appeared.
    ///
    /// - Parameters:
    ///   - test: The session whose weeks it moves.
    ///   - obeys: Whether the scroll view goes to the place that it is told at its start.
    init(on test: TestSession, obeys: Bool) {
        self.test = test
        scroll = StripScroll(session: test.session, clock: clock)
        scroll.appear()
        if obeys { obey() }
    }

    private static func spot(at point: Double) -> Spot { Spot(left: point, top: depth) }

    /// Flicks the strip and leaves it alone until it rests.
    ///
    /// - Parameters:
    ///   - way: How far the offset goes under the finger.
    ///   - momentum: How far the scroll view then runs on by itself, before it looks for a week.
    func flick(_ way: Double, momentum: Double) {
        let goal = push(way, momentum: momentum)
        run(to: goal, 1)
        scroll.change(from: .decelerating, to: .idle)
        obey()
    }

    /// Flicks the strip and lets a second finger come down on it while it runs.
    ///
    /// - Returns: Where the strip stood under the second finger.
    func flickAndStop(_ way: Double, momentum: Double) -> Double {
        let goal = push(way, momentum: momentum)
        run(to: goal, 0.4)
        scroll.follow(.lands(delay: 0, spot: nil))
        let week = test.week
        scroll.change(from: .decelerating, to: .interacting)
        test.clock.go(on: 1)
        scroll.follow(.leaves(tap: Self.spot(at: 300)))
        scroll.change(from: .interacting, to: .decelerating)
        scroll.change(from: .decelerating, to: .idle)
        obey()
        return week
    }

    /// Moves the strip with a wheel, which reports no touch.
    func turnWheel(_ way: Double) {
        scroll.change(from: .idle, to: .interacting)
        run(to: offset + way, 1)
        scroll.change(from: .interacting, to: .idle)
        obey()
    }

    /// Swipes over a trackpad, which reports no touch, and clicks while the strip still runs.
    ///
    /// - Returns: Where the strip stood under the pointer.
    func swipeAndClick(_ way: Double, momentum: Double, at point: Double) -> Double {
        scroll.change(from: .idle, to: .interacting)
        run(to: offset + way, 1)
        let goal = test.session.landing.landing(near: offset + momentum)
        scroll.change(from: .interacting, to: .decelerating)
        run(to: goal, 0.4)
        click(at: point)
        let week = test.week
        run(to: goal, 1)
        scroll.change(from: .decelerating, to: .idle)
        obey()
        return week
    }

    /// Clicks on the strip with a mouse, which reports nothing before.
    func click(at point: Double) {
        scroll.follow(.leaves(tap: Self.spot(at: point)))
    }

    /// Taps the strip at a distance from its left edge.
    func tap(at point: Double) {
        tap(Self.spot(at: point))
    }

    /// Taps a spot, which counts from the upper left corner of the strip.
    func tap(_ spot: Spot) {
        scroll.follow(.lands(delay: 0, spot: spot))
        test.clock.go(on: 0.1)
        scroll.follow(.leaves(tap: spot))
    }

    /// Puts a finger down, moves it, and lifts it.
    ///
    /// - Returns: Where the scroll view is going.
    private func push(_ way: Double, momentum: Double) -> Double {
        scroll.follow(.lands(delay: 0, spot: nil))
        scroll.change(from: .idle, to: .interacting)
        run(to: offset + way, 1)
        scroll.follow(.leaves(tap: nil))
        let goal = test.session.landing.landing(near: offset + momentum)
        scroll.change(from: .interacting, to: .decelerating)
        return goal
    }

    /// Goes a part of the way to an offset in small steps, but not beyond the ends.
    private func run(to end: Double, _ part: Double) {
        let start = offset
        // SwiftUI forgets the place that it was told as soon as a person scrolls.
        scroll.position = ScrollPosition()
        for step in 1...Self.steps {
            test.clock.go(on: 1.0 / 120)
            let next = start + (end - start) * part * Double(step) / Double(Self.steps)
            move(to: min(max(next, 0), 2 * StripScroll.middle))
        }
    }

    /// Goes where the scroll view was told to go, if it was.
    func obey() {
        if let goal = scroll.position.x { move(to: goal) }
    }

    private func move(to next: Double) {
        offset = next
        scroll.move(to: next)
    }

    deinit {
        // Nothing has to be given back.
    }
}
