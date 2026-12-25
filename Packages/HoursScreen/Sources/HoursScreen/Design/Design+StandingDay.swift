extension Design {
    /// The rows of the days of the week where they always stand.
    ///
    /// What is not named here is as in the opened week, for which `DayTime` has the numbers.
    enum StandingDay {
        /// From when to when the times go in every week, in hours.
        ///
        /// They take in all usual events of other calendars too, so they stand still while the
        /// strip runs.
        static let usual = 7.0...21

        /// The space beside the name of an event in its block.
        static let nameSide = 4.0
        /// A name beside its block, and the space before and behind it.
        static let name = TextStyle(size: Text.small, weight: .regular)
        static let nameAir = 6.0
        /// What stays free of lines around it: on both sides, and its height.
        static let nameGround = 2.0
        static let nameHeight = 18.0
        /// The least width of a block in which a name can be cut.
        static let leastCut = 42.0

        /// The name of the calendar whose events the days show, and the most room for it.
        static let calendar = TextStyle(size: Text.small, weight: .semibold)
        static let calendarWidth = 78.0
        /// The part of the way to the page in which the days get ready for these events, when all
        /// of them have left the line of the week.
        static let holdsCalendar = 0.85...1
        /// The part of the way from one calendar to another in which the new events come.
        ///
        /// The old ones go in the same part of the way back, so they are soon away.
        static let comesWithCalendar = 0.5...0.95

        /// What has room in the rows of one arrangement alone, on the way from it to the next one
        /// and in parts of this way: it goes where it stands, and comes when the rows have come to
        /// their leaf.
        static let goesForPage = 0.0...0.25
        static let comesInPage = 0.6...1
        static let goesForSheet = 0.0...0.2
        static let comesInSheet = 0.5...0.8
    }
}
