extension Design {
    /// How far the weeks beside the glass have their full tone when they belong to what is read.
    enum Nearness {
        static let inMonth = 0.7
        static let inYear = 0.32
        /// So many weeks from the cursor, the date of the present week is clear of the glass, and
        /// from there on it says that this week is now.
        static let clear = 0.8
    }

    /// The hairline around the weeks of the month or the year that is read.
    ///
    /// It hangs from the upper edge of the strip.
    enum Frame {
        /// The space between it and its weeks, for a month and for a year.
        static let pad = 2.667
        static let padInYear = 6.0
        /// How far it reaches below the line of the columns, around the names of the months.
        static let foot = 44.0
        /// The same on its way to a single week, which needs none.
        static let footInWeek = 28.0
        static let radius = 12.0
        /// The part of the way from a week to a month, or straight to a year, on which it comes.
        static let comes = 0.05...0.55
    }

    /// The edges of the screen, at which the strip fades because it goes on beyond them.
    enum Fade {
        static let left = 26.0
        /// With the letters of the weekdays beside the grid.
        static let leftOfDays = 31.0
        static let right = 26.0
        /// The part of its width in which nothing is left of the strip behind these letters.
        static let letters = 0.6
        /// What stays clear of the lines at the top and at the foot of the strip.
        static let top = 1.0
        static let foot = 0.5
    }

    /// The fine lines that hang from the line of the columns.
    enum Tick {
        static let week = 6.0
        static let day = 3.0
        static let month = 43.0
        /// The widths of a week between which the lines of the weeks and those of the days come.
        static let weekComes = 14.0...26
        static let dayComes = 24.0...50
        /// The part of the way into a year on which the lines of the months go.
        static let monthGoes = 0.0...0.6
        /// The line on which a side of the frame of a month stands goes in this part of the way to
        /// the frame.
        static let monthFramed = 0.0...0.6
    }
}
