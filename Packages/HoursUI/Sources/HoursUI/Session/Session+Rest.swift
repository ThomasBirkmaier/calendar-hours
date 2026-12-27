import Foundation
import HoursScreen

extension Session {
    /// The most weeks in a second at which digits can still be read while they roll.
    private static let readable = 4.0
    /// The time in which the speed is measured, in seconds.
    private static let instant = 0.01

    /// Whether nothing moves and nothing is held.
    ///
    /// What a pointer reads does not count.
    var isAtRest: Bool { !isUnderWay && !hold.isHeld }

    /// Returns whether the digits of a figure that changes at a moment roll.
    ///
    /// They do so only when no finger holds the strip and it hardly moves.
    func rolls(at moment: Date) -> Bool {
        guard !hold.hasFinger else { return false }
        let way = screen.pose(at: moment + Self.instant).week - screen.pose(at: moment).week
        return max(abs(way) / Self.instant, hold.speed) < Self.readable
    }
}
