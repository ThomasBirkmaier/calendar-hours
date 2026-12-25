extension Design {
    /// The places of the other calendars on the sheet, in the columns of their list.
    enum CalendarGrid {
        static let rows = 3
        static let places = rows * List.columns
    }

    /// The name of a month on the line of its hours.
    enum PeriodTitle {
        /// The least space between both.
        static let gap = 28.0
    }

    /// What stands beside the figure of the week in a wide window, as long as no days on site do.
    enum BesideFigure {
        /// The room for a cause, which ends at the right.
        static let width = 250.0
        static let lines = 2
        /// From its last line to the frame of the word that leads to what is missing.
        static let gap = 9.0
        /// The parts of the way from the column to a page in which a note goes where it stood and
        /// comes there.
        static let goes = 0.0...0.25
        static let comes = 0.6...1
    }
}
