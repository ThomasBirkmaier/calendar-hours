extension Design {
    /// The places of the other calendars on the sheet, in the columns of their list.
    enum CalendarGrid {
        static let rows = 3
        static let places = rows * List.columns
    }

    /// The name of a month on the line of its hours, and the days that it still needs below its
    /// days on site.
    enum PeriodTitle {
        /// The least space between name and hours.
        static let gap = 28.0
        /// The part of the way of the days on site on which the hours go below the name.
        static let hoursGoDown = 0.0...0.42
        /// The days that are needed, and the least space from the frame to them.
        static let note = TextStyle(size: Text.small, weight: .regular)
        static let noteAir = 3.0
    }

    /// What stands beside the figure of the week in a wide window, as long as no days on site do.
    enum BesideFigure {
        /// The room for a cause, which ends at the right.
        static let width = 250.0
        /// From it to the frame of the word that leads to what is missing.
        static let gap = 9.0
    }

    /// The notices in the toolbar of a window, in every arrangement.
    enum ToolbarNotices {
        /// Below this width of the window, title and button leave room for few letters only.
        static let narrow = 500.0
        /// The height of the toolbar, which lies above the heights of the room.
        static let toolbar = 52.0
        /// From the last button to the edge of the window, its width, and from it to the notices.
        static let side = 12.0
        static let button = 36.0
        static let gap = 6.0
        /// From line to line, and closer as soon as there are so many.
        static let line = 17.0
        static let closeLine = 15.0
        static let many = 3
        /// The height of the line around a question that stands alone, and below another notice.
        static let question = 23.0
        static let lowQuestion = 19.0
    }
}
