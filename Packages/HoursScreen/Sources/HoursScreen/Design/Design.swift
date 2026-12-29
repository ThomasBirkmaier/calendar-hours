/// The numbers of the design, each one once: lengths in points, times in seconds.
///
/// A range gives the value on a small and on a large screen; screens between them lie between.
enum Design {
    /// The strip of weeks.
    enum Strip {
        /// The width of a week while the strip shows a few weeks.
        static let week = 52.0...56
        /// The width of a week while the strip shows a quarter.
        static let weekInQuarter = 34.0...38
        /// The least and the most width of a week while the strip shows a year.
        ///
        /// Even in a wide window a year is narrower than a quarter, so a pinch never turns back.
        static let weekInYear = 1.0...19
        /// How far two fingers can pull a week before it goes back, as a part of its width.
        static let widest = 1.25
        /// How far a year has the strip for itself when its neighbours cannot be seen any more.
        static let wholeYear = 0.99
        /// So near to a year, in weeks, the strip stands on it.
        static let besideYear = 0.01
        /// The space on the left and on the right of a year.
        static let yearLeft = 14.0...20
        static let yearRight = 8.0...20
        /// The same for a year of days, with the letters of the weekdays on the left.
        static let daysLeft = 25.0...28
        static let daysRight = 8.0...14
        /// The space above the longest week, for the head of the cursor.
        static let head = 18.0
        /// The hours that fill the height at least, so that a short week looks short.
        static let leastHours = 40.0
        /// So many hours more would fit above the longest week.
        static let spareHours = 2.4
    }
}
