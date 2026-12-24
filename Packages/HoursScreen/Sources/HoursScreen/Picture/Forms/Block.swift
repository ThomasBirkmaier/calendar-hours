extension Mark {
    /// A day or an event: a rectangle with round corners.
    public struct Block: Hashable, Sendable {
        /// Its space.
        public let box: Box
        /// Its corners.
        public let corners: Corners
        /// The width of its outline, which lies inside of the box, or nil when it is filled.
        public let outline: Double?

        /// The edge of the block in straight pieces.
        var inPieces: Outline { Outline(around: box, corners, width: outline) }

        /// Returns how far the middle of the outline lies inside of a point of the edge.
        ///
        /// The corners of both have the same middle. The outline of a square corner is square too.
        func inset(at edge: Spot) -> (across: Double, down: Double) {
            guard let outline else { return (0, 0) }
            let isUpper = edge.top < box.top + box.height.half
            let radius = max(isUpper ? corners.upper : corners.lower, outline.half)
            func way(_ start: Double, _ end: Double) -> Double {
                outline.half * (max(1 - start / radius, 0) - max(1 - end / radius, 0))
            }
            return (
                across: way(edge.left - box.left, box.right - edge.left),
                down: way(edge.top - box.top, box.bottom - edge.top),
            )
        }

        /// Returns the block with its edges between the pixels of a screen.
        ///
        /// A block that is too small for an outline is filled, because nothing of its inside could
        /// be seen, and corners are never rounder than its shorter side allows.
        func sharp(on pixels: Pixels) -> Self {
            let space = pixels.box(box)
            let side = min(space.width, space.height)
            let line = outline.map(pixels.width)
            return Self(
                box: space,
                corners: Corners(
                    upper: min(corners.upper, side.half),
                    lower: min(corners.lower, side.half),
                ),
                outline: line.flatMap { $0 + $0 < side ? $0 : nil },
            )
        }
    }
}
