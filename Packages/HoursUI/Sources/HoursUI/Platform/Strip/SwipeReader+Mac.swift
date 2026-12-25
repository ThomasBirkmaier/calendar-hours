#if os(macOS)
    import CoreGraphics
    import Foundation

    /// Finds out which swipes of two fingers mean the strip.
    ///
    /// The first way of a swipe decides. One that sets out upright does nothing until it ends, also
    /// when it turns to the side.
    struct SwipeReader {
        /// Where a swipe goes.
        private enum Course {
            case open
            case across
            case upright
        }

        /// After so many seconds without an event, a swipe has ended.
        static let silence = 0.09

        private var course = Course.open
        private var last = -TimeInterval.infinity

        /// Returns one week for a notch, however fast the wheel turns.
        private static func notch(_ way: CGVector) -> [Swipe] {
            let amount = way.dx == 0 ? way.dy : way.dx
            return amount == 0 ? [] : [.turns(weeks: amount > 0 ? -1 : 1)]
        }

        /// Returns where a way goes, which is not yet known for one without a length.
        private static func course(of way: CGVector) -> Course {
            if way == .zero { return .open }
            return abs(way.dx) > abs(way.dy) ? .across : .upright
        }

        /// Returns what a turn means, one part after the other.
        ///
        /// - Parameters:
        ///   - turn: What the system reports.
        ///   - isOverStrip: Whether the pointer is over the strip. Only a wheel with notches has to
        ///     be there, because it goes up and down.
        /// - Returns: Nothing for a swipe that does not mean the strip.
        mutating func read(_ turn: WheelTurn, isOverStrip: Bool) -> [Swipe] {
            guard turn.isPrecise else { return isOverStrip ? Self.notch(turn.way) : [] }
            if turn.isFirst || turn.time - last > Self.silence { course = .open }
            last = turn.time
            let isNew = course == .open
            if isNew { course = Self.course(of: turn.way) }
            guard course == .across else { return [] }
            let way = turn.way.dx
            return (isNew ? [.begins] : []) + [turn.isMomentum ? .runsOn(way) : .moves(way)]
        }
    }
#endif
