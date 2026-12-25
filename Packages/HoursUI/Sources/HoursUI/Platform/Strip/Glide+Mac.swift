#if os(macOS)
    import Foundation

    /// The way of the strip after a hand has left it: fast at first, then ever slower.
    struct Glide {
        /// How long the push of a hand carries the strip on, in seconds of its speed.
        static let reach = 0.34
        /// How long it takes to about a third of the way that is left, in seconds.
        private static let times = 0.16...0.55
        /// So close to its goal, in points, the strip is there.
        private static let end = 0.5

        private let start: Double
        private let goal: Double
        private let time: Double

        /// Creates the way from one offset to another.
        ///
        /// It begins with the speed of the hand, as far as this fits the way.
        init(from start: Double, to goal: Double, push: Double) {
            self.start = start
            self.goal = goal
            let fitting = push == 0 ? 0 : (goal - start) / push
            time = min(max(fitting, Self.times.lowerBound), Self.times.upperBound)
        }

        /// Returns the offset some seconds after the hand has left, or nil once it is at the goal.
        func offset(after seconds: TimeInterval) -> Double? {
            let left = (goal - start) * exp(-seconds / time)
            return abs(left) < Self.end ? nil : goal - left
        }
    }
#endif
