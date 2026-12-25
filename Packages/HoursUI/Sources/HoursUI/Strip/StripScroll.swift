import HoursScreen
import Observation
import QuartzCore
import SwiftUI

/// Tells the session what the scroll view of the strip does.
///
/// The scroll view has no content of its own. It goes back to its middle at each rest, so nobody
/// comes to its ends.
@MainActor
@Observable
final class StripScroll {
    /// The width of its content in points.
    static let width = middle + middle
    /// Where it rests, further away from its ends than anybody goes without a rest.
    private static let middle = 500_000.0
    /// Further than any hand moves it between two frames.
    private static let leap = 100_000.0
    /// How late the scroll view can report that it moves.
    private static let delay = Duration.milliseconds(100)

    /// Where the scroll view has to go.
    var position = ScrollPosition()

    /// Where the scroll view is, which begins at its left end.
    @ObservationIgnored
    private var offset = 0.0
    @ObservationIgnored
    private var isTouched = false
    /// Where the finger came down on the strip.
    @ObservationIgnored
    private var finger: Spot?
    @ObservationIgnored
    private var isRunning = false
    @ObservationIgnored
    private var wait: Task<Void, Never>?
    private let session: Session
    private let clock: any Clock<Duration>

    /// Creates the link between a scroll view and a session.
    ///
    /// - Parameters:
    ///   - session: Decides what a movement means.
    ///   - clock: Measures how long the scroll view may take to report that it moves.
    init(session: Session, clock: any Clock<Duration>) {
        self.session = session
        self.clock = clock
    }

    /// Goes to the middle once the scroll view is there.
    ///
    /// On a Mac, a place that it gets any earlier is sometimes lost, as its content then has no
    /// width.
    func appear() {
        position.scrollTo(x: Self.middle)
    }

    /// Follows the finger on the strip, which the scroll view itself reports too late or never.
    func follow(_ touch: Touch) {
        finger = touch.finger
        switch touch {
        case .lands(let delay, _):
            session.meter?.touches(delay)
            wait?.cancel()
            isTouched = true
            takeHold()
        case .leaves(let tap):
            isTouched = false
            if let tap {
                session.tapStrip(at: tap)
                rest()
            } else {
                session.scroll(.lifted)
                waitForPhase()
            }
        }
    }

    /// Follows the offset of the scroll view.
    func move(to next: Double) {
        // When the scroll view goes to its middle, this is a new start for a hand that already
        // holds the strip, and not a way of it.
        let isHeld = isTouched || isRunning
        let isNewStart = isHeld && abs(next - offset) > Self.leap
        offset = next
        if isNewStart { takeHold() } else { session.scroll(.moved(next)) }
    }

    /// Follows the phases of the scroll view.
    ///
    /// Trackpads and wheels report no touch, so they take hold of the strip when it begins to move.
    func change(from last: ScrollPhase, to phase: ScrollPhase) {
        isRunning = phase != .idle
        if !isTouched, isRunning, last == .idle || phase == .interacting { takeHold() }
        rest()
    }

    /// Takes hold of the strip where the scroll view is.
    ///
    /// Only a finger also lies on it. A trackpad and a wheel move it from afar.
    private func takeHold() {
        session.touchStrip(at: finger, offset: offset)
        if !isTouched { session.scroll(.lifted) }
    }

    /// Ends the movement a little later, unless the scroll view goes on.
    ///
    /// It reports that it moves only some time after it has begun, which can be after the end of a
    /// quick flick. The next finger ends the wait, as it has one of its own.
    private func waitForPhase() {
        wait = Task {
            guard (try? await clock.sleep(for: Self.delay)) != nil else { return }
            rest()
        }
    }

    /// Ends the movement once no finger holds the strip and the scroll view stands still.
    private func rest() {
        guard !isTouched, !isRunning else { return }
        session.scroll(.rested)
        guard offset != Self.middle else { return }
        offset = Self.middle
        position.scrollTo(x: Self.middle)
        // Otherwise the next finger could come first and take the way to the middle for its own.
        CATransaction.flush()
    }

    deinit {
        // Nothing has to be given back.
    }
}
