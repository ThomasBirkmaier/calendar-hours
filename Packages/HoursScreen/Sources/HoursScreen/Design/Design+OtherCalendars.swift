import HoursCore

extension Design {
    /// The line of the other calendars.
    enum OtherCalendars {
        /// From the middle of the row of the line to the foot of its text.
        static let foot = 5.0
        /// From the upper edge of the row to this foot while the line is the header of a list.
        static let head = 25.0
        /// How many calendars always stand in the line.
        static let leastInLine = 2

        // Numbers of hours. No digit is wider than an 8, and the tenth takes room as well.
        private static let widestInWeek = 8.8
        private static let widestInMonth = 88.8
        private static let widestInYear = 888.8

        /// Returns hours whose figure is as wide as the figures in a period of a length become.
        static func widestHours(in unit: Period.Unit) -> Duration {
            switch unit {
            case .week: .hours(1) * widestInWeek
            case .month: .hours(1) * widestInMonth
            case .year: .hours(1) * widestInYear
            }
        }
    }
}
