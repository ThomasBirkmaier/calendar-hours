extension Mark {
    /// A line between two points.
    public struct Line: Hashable, Sendable {
        /// Where it begins.
        public let start: Spot
        /// Where it ends.
        public let end: Spot
        /// Its width, half of which lies on each side.
        public let width: Double

        /// The same line as one straight piece.
        var inPieces: Outline { Outline(points: [start, end], isClosed: false, width: width) }

        /// Returns the line with its sides and its ends between the pixels of a screen.
        ///
        /// It is upright or level, because the strip has no other lines.
        func sharp(on pixels: Pixels) -> Self {
            let isUpright = start.left == end.left
            let ends = [start, end]
                .map { spot in
                    Spot(
                        left: isUpright
                            ? pixels.side(near: spot.left, width: width)
                            : pixels.side(near: spot.left),
                        top: isUpright
                            ? pixels.edge(near: spot.top)
                            : pixels.middle(near: spot.top, width: width),
                    )
                }
            return Self(start: ends[0], end: ends[1], width: pixels.width(width))
        }
    }
}
