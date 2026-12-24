extension Mark {
    /// Any form in straight pieces, so short that round corners look round.
    public struct Outline: Hashable, Sendable {
        /// The ends of the pieces, in their order.
        public let points: [Spot]
        /// Whether another piece leads from the last point back to the first one.
        public let isClosed: Bool
        /// The width of the line along the pieces, or nil when the area between them is filled.
        public let width: Double?
    }
}
