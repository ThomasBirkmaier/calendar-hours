import Foundation
import HoursScreen
import SwiftUI

@testable import HoursUI

/// A finger on the strip, with everything that the system reports of it, in its order.
///
/// The order is the one of the simulator and of an iPhone.
@MainActor
struct Hand {
    private static let steps = 8

    let test: TestSession
    let scroll: StripScroll

    /// Where the scroll view rests.
    private let middle: Double

    init(on test: TestSession) {
        self.test = test
        scroll = StripScroll(session: test.session)
        middle = StripScroll.width / 2
    }

    /// Flicks the strip and leaves it alone until it rests.
    ///
    /// - Parameters:
    ///   - way: How far the offset goes under the finger.
    ///   - momentum: How far the scroll view then runs on by itself, before it looks for a week.
    func flick(_ way: Double, momentum: Double) {
        let goal = push(way, momentum: momentum)
        run(from: middle + way, to: goal, 1)
        scroll.change(from: .decelerating, to: .idle)
        scroll.move(to: middle)
    }

    /// Flicks the strip and lets a second finger come down on it while it runs.
    ///
    /// - Returns: Where the strip stood under the second finger.
    func flickAndStop(_ way: Double, momentum: Double) -> Double {
        let goal = push(way, momentum: momentum)
        run(from: middle + way, to: goal, 0.4)
        scroll.follow(.lands(delay: 0))
        let week = test.week
        scroll.change(from: .decelerating, to: .interacting)
        test.clock.go(on: 1)
        scroll.follow(.leaves(tap: 300))
        scroll.change(from: .interacting, to: .decelerating)
        scroll.change(from: .decelerating, to: .idle)
        return week
    }

    /// Taps the strip at a point.
    func tap(at point: Double) {
        scroll.follow(.lands(delay: 0))
        test.clock.go(on: 0.1)
        scroll.follow(.leaves(tap: point))
    }

    /// Puts a finger down, moves it, and lifts it.
    ///
    /// - Returns: Where the scroll view is going.
    private func push(_ way: Double, momentum: Double) -> Double {
        scroll.follow(.lands(delay: 0))
        scroll.change(from: .idle, to: .interacting)
        run(from: middle, to: middle + way, 1)
        scroll.follow(.leaves(tap: nil))
        let proposed = middle + way + momentum
        let goal = test.session.screen.landing(near: proposed, at: test.clock.now)
        scroll.change(from: .interacting, to: .decelerating)
        return goal
    }

    /// Goes a part of a way in small steps.
    private func run(from start: Double, to end: Double, _ part: Double) {
        for step in 1...Self.steps {
            test.clock.go(on: 1.0 / 120)
            scroll.move(to: start + (end - start) * part * Double(step) / Double(Self.steps))
        }
    }
}
