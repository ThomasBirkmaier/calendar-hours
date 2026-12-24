/// The numbers of the design, each one once: lengths in points, times in seconds.
///
/// A range gives the value on a small and on a large screen; screens between them lie between.
enum Design {
    /// The strip of weeks and the line that shows the target on it.
    enum Strip {
        /// The width of a week while the strip shows a few weeks.
        static let week = 56.0
        /// The width of a week while the strip shows a quarter.
        static let weekInQuarter = 38.0
        /// The least and the most width of a week while the strip shows a year.
        ///
        /// Even in a wide window a year is narrower than a quarter, so a pinch never turns back.
        static let weekInYear = 1.0...19
        /// How wide two fingers can pull a week before it goes back.
        static let widestWeek = 70.0
        /// The space on each side of a year.
        static let margin = 20.0
    }
}

extension ClosedRange<Double> {
    /// Returns the value that lies a part of the way between the bounds.
    func value(at part: Double) -> Double {
        lowerBound.mixed(with: upperBound, part)
    }
}
