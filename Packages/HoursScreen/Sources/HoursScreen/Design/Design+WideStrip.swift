extension Design {
    /// A year on the strip of a wide window, whose weeks have more room than on a phone.
    enum WideYear {
        /// The widths of a week between which its days take the place of one bar.
        ///
        /// They lie close together, so while an edge of the window moves both are hardly ever seen.
        static let keepsDays = 14.8...15
        /// The part of the way into a year on which the dates in the grid of days go.
        static let datesGo = 0.0...0.5

        /// How far the week beside the one at the cursor moves away from it, and the widths of a
        /// week through which this gets less.
        static let aside = 3.6...4.5
        static let asideShrinks = 14.0...28
        /// So many weeks on each side move, each one less than the one before it.
        static let weeksAside = 8.0
        /// How far the ends of the line at a target stay from the edge of the glass, as its rims
        /// show them.
        static let endsClear = 2.0
    }
    /// The texts below the strip of a wide window.
    ///
    /// Nobody can measure a text here, so half of the most that each kind takes stands in for it.
    enum WideLabel {
        static let date = 9.0
        /// A date with its month, such as "28 May".
        static let longDate = 23.25
        static let hours = 16.0
        static let shortMonth = 13.0
        static let month = 36.0

        /// How far a text is from the edge of the window while it comes.
        static let edgeFades = 0.0...12
        /// From the line of a month to a long date behind it.
        static let besideLine = 6.0
        /// The width of a week from which on a long date fits into the glass beside this line.
        static let longDateFits = 52.0
        /// The widths of a week between which a long date comes, because in a narrower one it
        /// touches the next date.
        static let longDateComes = 40.0...46
        /// The room of a date without its month, so that a long one beside it can take more.
        static let dateRoom = 24.0
        /// The months of a year have their full names when four weeks are wider than this.
        static let fullNames = 78.0
        static let weeksOfMonth = 4.0
        /// The parts of the way to a wide window in which the names of the months go down from
        /// where the dates of the weeks will stand, and in which these dates come.
        static let namesFall = 0.0...0.5
        static let feetCome = 0.5...1
    }
    /// The frame around a figure that is open in a page and in a sheet.
    enum WideFrame {
        /// From the frame of the week to the foot of the words above its days on site, and from
        /// the middle of its bar to the frame.
        ///
        /// The row of the month on the sheet reaches as far, because both stand side by side.
        static let head = 24.0
        static let foot = 14.0
        /// So much further it goes around the open hours of the month on the sheet, below which the
        /// time with the commute stands.
        static let commute = 12.0
        /// How far the frame stays at least above the foot of the times of day.
        static let times = 15.0
        /// The space of the chevron behind the words above the days on site.
        static let chevron = 17.0
        /// The part of the way of the days on site on which the words above those of the week go in
        /// the column of a window.
        static let titleGoes = 0.0...0.3
    }
}
