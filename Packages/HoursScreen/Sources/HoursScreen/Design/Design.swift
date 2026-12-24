/// The numbers of the design, each one once: lengths in points, times in seconds.
///
/// A range gives the value on a small and on a large screen; screens between them lie between.
enum Design {
    /// The strip of weeks.
    enum Strip {
        /// The widths of a small and of a large screen.
        static let screens = 402.0...420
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

        /// Returns how far a screen of a width has grown from a small to a large one, from 0 to 1.
        static func growth(_ width: Double) -> Double { width.part(of: screens) }

        /// Returns the width of a week while a strip of a width shows a few weeks.
        static func week(on width: Double) -> Double { week.value(at: growth(width)) }
    }

    /// The dates and the names of the months below the strip.
    enum Label {
        // All of them have one size for every size of the text of the device, because their room
        // does not grow.
        private static let size = 13.0
        static let plain = TextStyle(size: size, weight: .medium)
        static let height = 19.0
        /// The space on each side of a text.
        static let side = 3.0
        /// The space between the edge of the screen and the name of a month.
        static let edge = 12.0
        /// The room in which every month fits with three letters.
        static let shortMonth = 28.0
    }
}

extension ClosedRange<Double> {
    /// Returns the value that lies a part of the way between the bounds.
    func value(at part: Double) -> Double {
        lowerBound.mixed(with: upperBound, part)
    }
}
