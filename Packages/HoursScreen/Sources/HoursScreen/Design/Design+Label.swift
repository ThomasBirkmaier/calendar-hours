extension Design {
    /// The dates, the hours and the names of the months below the line of the columns.
    enum Label {
        // All of them have one size for every size of the text of the device, because their room
        // does not grow.
        private static let size = Design.Text.small
        private static let smallSize = 11.0
        static let plain = TextStyle(size: size, weight: .medium)
        /// What is read, and the date of the present week.
        static let read = TextStyle(size: size, weight: .semibold)
        /// The date of today in the grid of days.
        static let today = TextStyle(size: size, weight: .bold)
        /// The figures of the months in a year that is too narrow for the others.
        static let small = TextStyle(size: smallSize, weight: .medium)
        static let smallRead = TextStyle(size: smallSize, weight: .semibold)
        /// The height of a room, in whose middle the text stands.
        static let height = 16.0

        /// The feet of the dates and of the names of the months below the line of the columns.
        static let first = 20.0
        static let second = 39.0
        /// The foot of the names in a year.
        static let secondInYear = 38.0
        /// The foot of the names in a month of days on site, which has no hours of its weeks.
        static let secondOfDays = 24.0

        /// The space between the line of a month and its name, and between the name and the line
        /// of the next month.
        static let besideLine = 8.0
        /// The space between the name of a month and the left and the right edge of the screen.
        static let left = 12.0
        static let right = 6.0
        /// The space between two names in a year.
        static let between = 3.0
        /// After so many weeks on the way to another year, December and January have drawn back.
        static let parting = 2.0
        /// The room in which every month fits with three letters, and the one in which figures
        /// with three digits do.
        static let shortMonth = 28.0
        static let figure = 25.3

        /// The ways of the middle of a week from an edge of the screen on which its text comes.
        static let edgeFades = 7.0...20
        /// How far a single week is read while the dates come.
        static let datesCome = 0.5...1
        /// How far a single week is left while the hours of the weeks of a month come.
        static let hoursCome = 0.5...1
        /// The widths of a week between which they come, so that those of two weeks never touch.
        static let hoursFit = 30.0...33
        /// The part of the way into the days on site on which they go.
        static let hoursGo = 0.0...0.4
        /// How near a week is to the cursor while its text and the line at its target turn from
        /// soft to ink.
        static let turns = 0.3...0.7
        /// The part of the way into the days on site on which the names rise into this space.
        static let namesRise = 0.4...1
        /// The part of the way into a year on which the names on the strip go, and the one on
        /// which those of the year come.
        static let namesGo = 0.0...0.5
        static let yearComes = 0.5...1
    }
}
