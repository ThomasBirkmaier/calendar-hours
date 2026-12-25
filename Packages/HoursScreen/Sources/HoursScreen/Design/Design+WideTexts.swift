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
}
