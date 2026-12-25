extension Design {
    /// The list of all calendars without a role, below the line that names their period.
    enum List {
        /// So many calendars stand beside one another in a line, with a gap between them.
        static let columns = 2
        static let gap = 28.0
        /// From the upper edge of the row of the other calendars to the first line of the list.
        static let head = 34.0
        /// How high a line is, as the space allows.
        static let line = 34.0...44
        /// From the last line to the strip.
        static let foot = 6.0
        /// The strip keeps at least this height.
        static let strip = 80.0
    }
}
