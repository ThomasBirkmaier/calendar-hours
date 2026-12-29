#if os(macOS)
    import CoreGraphics
    import Foundation

    /// Finds out which swipes of two fingers mean the strip.
    ///
    /// Fingers that come down roll a little, and those that only lie there drift. So a swipe means
    /// the strip once it has gone some way to the side, and further to the side than up or down.
    struct SwipeReader {
        /// After so many seconds without an event, a swipe has ended.
        static let silence = 0.09
        /// So many points a swipe goes to the side before it moves the strip.
        static let slack = 10.0

        /// The whole way of a swipe that does not mean the strip yet.
        private var way = CGVector.zero
        private var movesStrip = false
        private var last = -TimeInterval.infinity

        /// Returns one week for a notch, however fast the wheel turns.
        private static func notch(_ way: CGVector) -> [Swipe] {
            let amount = way.dx == 0 ? way.dy : way.dx
            return amount == 0 ? [] : [.turns(weeks: amount > 0 ? -1 : 1)]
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
            // Momentum belongs to the swipe before it, however late it comes.
            if turn.isMomentum { return movesStrip ? [.runsOn(turn.way.dx)] : [] }
            if turn.isFirst || turn.time - last > Self.silence {
                way = .zero
                movesStrip = false
            }
            last = turn.time
            return movesStrip ? [.moves(turn.way.dx)] : start(turn.way)
        }

        /// Adds a part to the way of a swipe, and takes hold of the strip once it is far enough.
        ///
        /// The strip goes on from where it is, without a leap over the way until then.
        private mutating func start(_ part: CGVector) -> [Swipe] {
            way.dx += part.dx
            way.dy += part.dy
            let across = abs(way.dx)
            guard across > Self.slack, across > abs(way.dy) else { return [] }
            movesStrip = true
            return [.begins, .moves(way.dx > 0 ? across - Self.slack : Self.slack - across)]
        }
    }
#endif
