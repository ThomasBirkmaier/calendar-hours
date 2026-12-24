extension Mark {
    /// A line around a box, with round corners at its foot and open at its top.
    public struct Frame: Hashable, Sendable {
        /// The box, on whose edges the middle of the line lies.
        public let box: Box
        /// How round the corners are.
        public let radius: Double
        /// The width of the line.
        public let width: Double
    }
}
