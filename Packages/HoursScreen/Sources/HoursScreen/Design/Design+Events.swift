extension Design {
    /// The events of an other calendar, in rows below the line that names it.
    enum Events {
        /// The height of a row, which holds one event with a title of one line.
        static let row = 34.0
        /// From one line of an event to the next one.
        static let line = 19.0
        /// From the middle of a line to the foot of its text.
        static let foot = 5.0
        /// From the foot of the line of the calendars to the first row.
        static let head = 9.0
        /// The strip gives all its height above this to the rows.
        static let strip = 94.0...124
        /// From the left margin to the end of the dates and to the titles.
        static let dates = 56.0
        static let titles = 68.0
        /// The same in a year, where the dates have their month.
        static let datesInYear = 88.0
        static let titlesInYear = 100.0
        /// With less room than this beside its times, a title has them below it.
        static let leastTitle = 90.0
    }

    /// The sheet with all events of a day of the opened week, around the row of this day.
    enum DaySheet {
        /// From the sheet to the edges of the window.
        static let side = 8.0
        /// From the left margin to the titles, which begin where the times of day do.
        static let titles = 68.0
        /// The height of an event, and how much higher it is with each further line of its title.
        static let event = 21.0
        static let line = 16.0
        /// From the middle of a line to the foot of its text.
        static let foot = 4.7
        /// The space at the end of the sheet that is not the row of the day.
        static let pad = 6.0
        /// What stays clear below the foot of the figure, whose frame ends there.
        static let head = 20.0
    }
}
