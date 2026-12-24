extension Mark {
    /// A line around a box, with round corners at its foot and open at its top.
    public struct Frame: Hashable, Sendable {
        /// The box, on whose edges the middle of the line lies.
        public let box: Box
        /// How round the corners are.
        public let radius: Double
        /// The width of the line.
        public let width: Double

        /// Returns the frame with the sides of its line between the pixels of a screen.
        func sharp(on pixels: Pixels) -> Self {
            let left = pixels.middle(near: box.left, width: width)
            let top = pixels.edge(near: box.top)
            let space = Box(
                left: left,
                top: top,
                width: pixels.middle(near: box.right, width: width) - left,
                height: pixels.middle(near: box.bottom, width: width) - top,
            )
            return Self(box: space, radius: radius, width: pixels.width(width))
        }
    }
}
