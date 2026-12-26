import HoursCore

extension Design {
    /// The line of the other calendars.
    enum OtherCalendars {
        /// From the middle of a row to the foot of its text, in the line of the calendars and in
        /// the rows of its titles and events.
        static let foot = 5.0
        /// From the upper edge of the row to this foot while the line is the header of a list.
        static let head = 25.0

        // Numbers of hours. No digit is wider than an 8, and the tenth takes room as well.
        private static let widestInWeek = 8.8
        private static let widestInMonth = 88.8
        private static let widestInYear = 888.8
        private static let widestOfAll = 8_888.8

        /// Returns hours whose figure is as wide as the figures in a period of a length become.
        ///
        /// That of an open calendar has a digit more. All of its name is on show, which would be
        /// cut at another letter in a week with more hours.
        static func widestHours(in unit: Period.Unit, isOpen: Bool) -> Duration {
            switch unit {
            case .week: .hours(1) * (isOpen ? widestInMonth : widestInWeek)
            case .month: .hours(1) * (isOpen ? widestInYear : widestInMonth)
            case .year: .hours(1) * (isOpen ? widestOfAll : widestInYear)
            }
        }
    }
}
