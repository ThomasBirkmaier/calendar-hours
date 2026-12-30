import Foundation
import HoursScreen

/// What has hold of the strip, and how fast the strip goes under it.
struct Hold {
    /// The state of the strip under a hand.
    private enum Grip {
        /// Nothing holds it.
        case free
        /// A finger lies on it.
        case finger
        /// The momentum of a finger or a trackpad moves it.
        case momentum
    }

    /// How long after two fingers have ended their zoom, in seconds, one of them can still leave.
    private static let leaving = 0.3

    private var grip = Grip.free
    private var isPulled = false
    private var isPinched = false
    private var lastPinch: Date?
    private var last: (week: Double, moment: Date)?

    /// How many weeks the strip goes in a second by its momentum.
    private(set) var speed = 0.0

    /// Whether a finger holds the strip or pulls it from above.
    var hasFinger: Bool { grip == .finger || isPulled || isPinched }
    /// Whether anything holds the strip, also its own momentum.
    var isHeld: Bool { hasFinger || grip == .momentum }

    /// Follows the scroll view of the strip.
    ///
    /// - Parameters:
    ///   - scroll: What the scroll view reports.
    ///   - week: The week under the cursor after this.
    ///   - moment: When this happened.
    mutating func follow(_ scroll: Scroll, week: Double, at moment: Date) {
        switch scroll {
        case .touched: grip = .finger
        case .lifted: grip = .momentum
        case .moved, .thrown: break
        case .rested: grip = .free
        }
        if let last, moment > last.moment {
            speed = abs(week - last.week) / moment.timeIntervalSince(last.moment)
        }
        last = isHeld ? (week, moment) : nil
        if !isHeld { speed = 0 }
    }

    /// Follows a finger above the strip.
    mutating func follow(_ drag: Drag) { isPulled = drag.isHeld }

    /// Follows two fingers.
    ///
    /// - Parameters:
    ///   - pinch: What they do.
    ///   - moment: When they do it.
    mutating func follow(_ pinch: Pinch, at moment: Date) {
        if isPinched || pinch.isHeld { lastPinch = moment }
        isPinched = pinch.isHeld
    }

    /// Returns whether a button is meant that a finger leaves at a moment.
    ///
    /// One of two fingers that zoom may have come down on it.
    func meansButton(at moment: Date) -> Bool {
        guard !isPinched, let lastPinch else { return !isPinched }
        return abs(moment.timeIntervalSince(lastPinch)) > Self.leaving
    }
}
