extension Design {
    /// The columns above the strip: the hours on the left and the days on site on the right.
    ///
    /// The days on site get more space while they are open.
    enum Columns {
        /// The space on the left and on the right of everything.
        static let margin = 20.0
        /// The width of the days on site.
        static let share = 74.0...86
        /// How much more it takes at most in a wider window.
        static let wider = 64.0
        /// From the end of the hours to there.
        static let gap = 22.0...28
        /// The width of the hours while the days on site are open, together with the gap.
        static let hoursOfDays = 120.0...128
        static let gapOfDays = 20.0...24
        /// From the hairline to the days on site while they are open.
        static let lineOfDays = 12.0
        /// How far beyond the edge of the screen the hairline lies when nobody uses them, so that
        /// no pixel of it is left.
        static let beyond = 1.0
        /// On a leaf over whose edge they cannot go, how much room the days on site have from where
        /// on something of them is seen to where all is, and before how much of it is taken.
        static let seen = 0.55...1
        static let taken = 0.0...0.55
    }

    /// The upright hairline between the hours of the week and its days on site.
    enum Upright {
        /// From the foot of the headline to its upper end, and from the line of the week to its
        /// lower one.
        static let head = 14.0
        static let foot = 32.0
        /// The same from the bar of the days on site where the days of the week always stand.
        static let footOfPage = 3.0
    }

    /// The figures of the week.
    ///
    /// The widths are those of the widest figure, as a part of the size of its text.
    enum Figure {
        /// Hours such as 38.8.
        static let hours = 2.127
        /// All days on site, as a percentage.
        static let share = 3.082
        /// What the target takes beside the hours, and how far a figure can reach into the gap.
        static let target = 74.0...92
        static let over = 2.0
        /// How much larger the hours are when no days on site stand beside them, and how high they
        /// reach at most where no headline stands above them.
        static let alone = 1.1
        static let highest = 3.0
    }

    /// The parts of the row of a month or a year, below the foot of its text.
    enum Row {
        /// The middle of the line that shows the hours.
        static let line = 13.0
        /// The foot of the small text below it.
        static let note = 36.0
    }
}
