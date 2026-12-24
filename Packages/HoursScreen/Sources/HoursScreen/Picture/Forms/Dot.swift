extension Mark {
    /// A dot such as a day off, or a ring.
    public struct Dot: Hashable, Sendable {
        /// Its middle.
        public let middle: Spot
        /// Its radius, which for a ring is that of the middle of its line.
        public let radius: Double
        /// The width of the line of a ring, or nil when it is filled.
        public let outline: Double?

        /// The same dot in straight pieces.
        var inPieces: Outline {
            Outline(
                around: Box(left: middle.left, top: middle.top, width: 0, height: 0)
                    .grown(by: radius, atEnds: radius),
                Corners(upper: radius, lower: radius),
                width: outline,
            )
        }

        /// Returns the dot with a line in whole pixels.
        ///
        /// Its place stays, because it has no straight edge.
        func sharp(on pixels: Pixels) -> Self {
            Self(middle: middle, radius: radius, outline: outline.map(pixels.width))
        }
    }
}
