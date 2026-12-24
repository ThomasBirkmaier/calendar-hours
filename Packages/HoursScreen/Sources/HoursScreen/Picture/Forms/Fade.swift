extension Mark {
    /// A sheet that is full up to one place and gets thinner from there to another one.
    public struct Fade: Hashable, Sendable {
        /// Its space.
        public let box: Box
        /// Up to where it is full, from the left edge of the screen.
        public let full: Double
        /// From where on it is empty.
        public let empty: Double

        /// Returns the fade with the edges of its space between the pixels of a screen.
        func sharp(on pixels: Pixels) -> Self {
            Self(box: pixels.box(box), full: full, empty: empty)
        }
    }
}
