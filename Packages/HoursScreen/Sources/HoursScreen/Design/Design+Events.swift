import HoursCore

extension Design {
    /// The titles of an other calendar or of the work, with the events of the open one, in rows
    /// below the line that names the calendar.
    enum Events {
        /// The height of a row, which holds a title of one line or an event.
        static let row = 34.0
        /// From one line of a title to the next one.
        static let line = 19.0
        /// From the foot of the line of the calendars to the first row.
        static let head = 9.0
        /// The strip gives all its height above this to the rows.
        static let strip = 94.0...124
        /// From the left margin to the end of the dates in a year.
        ///
        /// They have their month there. Otherwise they stand as in the opened week, for which
        /// `DayTime` has the number.
        static let datesInYear = 88.0
        /// Hours as wide as those of most titles become, because no digit is wider than an 8.
        static let widestHours: Duration = .hours(1) * widest

        private static let widest = 88.88
    }

    /// The sheet with all events of a day of the opened week, around the row of this day.
    enum DaySheet {
        /// The height of an event, and how much higher it is with each further line of its title.
        static let event = 21.0
        static let line = 16.0
        /// The space at the end of the sheet that is not the row of the day.
        static let pad = 6.0
        /// What stays clear below the foot of the figure, whose frame ends there.
        static let head = 20.0
        /// How far the week has to be open so that the rows of its days still rest.
        static let stays = 0.9
    }
}
