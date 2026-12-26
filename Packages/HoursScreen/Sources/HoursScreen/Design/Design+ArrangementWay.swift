extension Design {
    /// The way from the column to the page, in parts of it.
    enum PageWay {
        /// The figure, the rows and the strip go to their places while the days come loose.
        static let rows = 0.0...Opening.falling
        /// First month and year draw back to their halves, then the year rises to the side of the
        /// month.
        static let halves = 0.0...0.5
        static let rises = 0.4...1
        /// What has room in the week of one arrangement alone goes where it stands, and comes when
        /// the week has come to its leaf.
        static let ofWeekGoes = 0.0...0.25
        static let ofWeekComes = 0.6...1
        /// The other calendars go below the year and come above the month, with their place changed
        /// while nothing of them is seen.
        static let othersGo = 0.0...0.18
        static let othersChange = 0.45
        static let othersCome = 0.85...1
        static let indexComes = 0.7...1

        /// The widths of a window from which on it has some and all room for a page, for its
        /// halves, for month and year side by side and for the other calendars above them.
        ///
        /// What is left of a page in one that gets narrow at once counts only as far as that. Each
        /// of these but the first needs all of the one before it: the year rises only beside a
        /// month that has drawn back to its half, and what stands above both waits for it.
        static let room = 520.0...660
        static let roomForHalves = 500.0...630
        static let roomForRise = 630.0...650
        static let roomForOthers = 650.0...656
    }

    /// The way from the page to the sheet, in parts of it.
    enum SheetWay {
        /// The days and the year draw back to their leaves, then the year rises along the index
        /// line.
        static let leaves = 0.0...0.5
        static let year = 0.3...0.8
        /// What has room in the week of one arrangement alone, as on the way to the page.
        static let ofWeekGoes = 0.0...0.2
        static let ofWeekComes = 0.5...0.8
        /// Month and other calendars would have to pass something, so they go where they stand and
        /// come where they will.
        static let goes = 0.0...0.3
        static let changes = 0.45
        static let monthComes = 0.6...0.95
        static let othersCome = 0.78...0.98
        /// The index line rises when no text is in its way any more.
        static let indexRises = 0.76...1
        /// From the last day to this line until then.
        static let indexHead = 4.0
        /// The widths of a window from which on two leaves have some and all room.
        static let room = 860.0...1_020
    }

    /// The small texts of month and year on each of both ways.
    enum NotesWay {
        static let leave = 0.0...0.2
        static let come = 0.85...1
        /// The time with the commute leaves a column sooner, because its row gets lower.
        static let commuteLeaves = 0.0...0.1
    }
}
