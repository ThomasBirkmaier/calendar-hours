extension Mark {
    /// A line between two points.
    public struct Line: Hashable, Sendable {
        /// Where it begins.
        public let start: Spot
        /// Where it ends.
        public let end: Spot
        /// Its width, half of which lies on each side.
        public let width: Double
    }
}
