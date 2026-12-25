extension Design {
    /// The texts in the grid of days.
    enum Grid {
        /// The part of the way from the hours into the grid on which the dates come, and the widths
        /// through which a week grows meanwhile.
        static let datesCome = 0.7...1
        static let datesFit = 24.0...31
        /// The room of a date in the middle of its day.
        static let date = 20.0
        /// How near a day on site is, on the way from grey to its full tone, when its date turns
        /// from dark to light.
        static let dateTurns = 0.3

        /// How far left of the middle the dot of a day off stands when it has work.
        static let dotAside = 10.0
        /// From the middle of this dot to the room of the date beside it: in a month, where both
        /// just fit into the week, and in a few weeks, with the widths through which a week grows
        /// meanwhile.
        static let dateBesideDot = 7.0...16
        static let dateGoesAside = 38.0...52
        static let roomBesideDot = 18.0
        /// The widths of a week between which this date comes, once the dot has made room for it.
        static let dateFitsBesideDot = 30.0...33

        /// The part of the way into the grid on which the letters of the weekdays come.
        static let lettersCome = 0.5...1
        /// The room of a letter.
        static let letter = 14.0
        /// From the left edge of the screen to the middle of the letters, in the column and in a
        /// wide window.
        static let letters = 11.0...14
        /// The same from the middle of the letters to the first week of a year, and how close to
        /// the edge of the screen they come there.
        static let lettersBesideYear = 16.0...20
        static let leastLetters = 9.0
    }
}
