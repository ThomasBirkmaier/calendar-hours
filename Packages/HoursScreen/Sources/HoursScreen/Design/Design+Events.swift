extension Design {
    /// The events of an other calendar, in rows below the line that names it.
    enum Events {
        /// The height of a row, which holds one event with a title of one line.
        static let row = 34.0
        /// How much of one row more is seen, so that a long list shows that it goes on.
        static let nextRow = 0.5
        /// From the foot of the line to the first row.
        static let head = 9.0
        /// The strip gives so much height to the rows that at least this is left.
        static let strip = 94.0...124
        /// From the left margin to the end of the dates and to the titles.
        static let dates = 56.0
        static let titles = 68.0
        /// The same in a year, where the dates have their month.
        static let datesInYear = 88.0
        static let titlesInYear = 100.0
    }

    /// The sheet with all events of a day of the opened week.
    ///
    /// The day and its date stay free on the left of it.
    enum DaySheet {
        /// From the left margin to the sheet, and from there to the edge of the window.
        static let left = 62.0
        static let side = 8.0
        /// The height of a line, and the space above the first and below the last one.
        static let line = 22.0
        static let pad = 6.0
        /// From the block of the day to the sheet.
        static let gap = 5.0
        /// What stays clear below the frame around the figures of the week and above the strip.
        static let head = 15.0
        static let foot = 6.0
    }
}
