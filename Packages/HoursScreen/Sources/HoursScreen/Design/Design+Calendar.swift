extension Design {
    /// One calendar on the strip in place of the work.
    enum Calendar {
        /// The space above the longest week, for the head of the cursor.
        static let head = 14.0
        /// So many times the hours of the longest week would fill the height, so the figure of the
        /// calendar does not look like that of the work.
        static let spare = 1.45
        /// The hours that the longest week has at least, so that a short one looks short.
        static let leastHours = 2.0
        static let radius = 3.0
        /// How far above the block the hairline of the cursor ends.
        static let clear = 3.0
    }
}
