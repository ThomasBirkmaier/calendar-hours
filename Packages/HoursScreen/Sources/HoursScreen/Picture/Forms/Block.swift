extension Mark {
    /// A day or an event: a rectangle with round corners.
    public struct Block: Hashable, Sendable {
        /// Its space.
        public let box: Box
        /// Its corners.
        public let corners: Corners
        /// The width of its outline, which lies inside of the box, or nil when it is filled.
        public let outline: Double?

        /// The same block in straight pieces.
        var inPieces: Outline {
            let inside = (outline ?? 0).half
            return Outline(
                around: box.grown(by: -inside, atEnds: -inside),
                Corners(
                    upper: max(corners.upper - inside, 0),
                    lower: max(corners.lower - inside, 0),
                ),
                width: outline,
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
