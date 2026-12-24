extension Mark {
    /// A day or an event: a rectangle with round corners.
    public struct Block: Hashable, Sendable {
        /// Its space.
        public let box: Box
        /// Its corners.
        public let corners: Corners
        /// The width of its outline, which lies inside of the box, or nil when it is filled.
        public let outline: Double?
    }
}
