extension Design {
    /// The texts in the grid of days.
    enum Grid {
        /// The part of the way from the hours into the grid on which the dates come, and the widths
        /// through which a week grows meanwhile.
        static let datesCome = 0.7...1
        static let datesFit = 24.0...31
        /// The room of a date in the middle of its day.
        static let date = 20.0
        /// How near a day on site is, on the way from grey to its full tone, while its date turns
        /// from dark to light.
        static let dateTurns = 0.2...0.4

        /// How far left of the middle the dot of a day off stands when it has work, how far right
        /// of it the room of its date begins, and how wide that is.
        static let dotAside = 10.0
        static let dateBesideDot = 6.0
        static let roomBesideDot = 18.0

        /// The part of the way into the grid on which the letters of the weekdays come.
        static let lettersCome = 0.5...1
        /// How far the letters stand from the left edge of the screen to their middle, and the same
        /// in a year on small and on large screens.
        static let letters = 11.0
        static let lettersInYear = 9.0...12
    }
}
