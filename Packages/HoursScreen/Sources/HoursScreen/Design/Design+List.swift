extension Design {
    /// The list of all other calendars, below the line that names their period.
    enum List {
        /// So many calendars stand beside one another in a line, with a gap between them.
        static let columns = 2
        static let gap = 28.0
        /// The dot in the colour of a calendar, and what stays free between it and the name.
        static let dot = 8.0
        static let behindDot = 8.0
        /// From the upper edge of the row of the other calendars to the first line of the list.
        static let head = 34.0
        /// How high a line is, as the space allows.
        static let line = 34.0...44
        /// From the last line to the strip.
        static let foot = 6.0
        /// The strip keeps at least this height.
        static let strip = 80.0
        /// So long after the tap the strip begins to make room, in seconds.
        static let opens = 0.04
        /// How long the rows take to go before the strip takes its room back, in seconds.
        static let closes = 0.216
        /// So far the list has opened when the first of its rows come, and when all of them stand.
        static let rows = 0.6...1.0
    }
}
