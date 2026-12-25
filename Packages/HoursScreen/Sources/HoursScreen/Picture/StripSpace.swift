/// Where the strip lies at one moment, and how wide its weeks are there at each zoom.
struct StripSpace: Hashable {
    /// What stays free on both sides of a year.
    struct Sides: Hashable {
        let left: Double
        let right: Double

        /// Returns the sides a part of the way to other ones.
        func mixed(with other: Self, _ part: Double) -> Self {
            Self(
                left: left.mixed(with: other.left, part),
                right: right.mixed(with: other.right, part),
            )
        }
    }

    /// Where the strip lies.
    let frame: Box
    /// The place of the cursor while the weeks run below it.
    let cursor: Double
    /// How far the screen has grown from a narrow to a wide one, from 0 to 1.
    let growth: Double
    /// The width of a week while the strip shows a few weeks, and while it shows a quarter.
    let week: Double
    let weekInQuarter: Double
    /// The least and the most width of a week while the strip shows a year.
    let weekInYear: ClosedRange<Double>
    /// The sides of a year of hours, and of one of days with the letters of the weekdays on the
    /// left.
    let besideYear: Sides
    let besideDays: Sides
}

extension StripSpace {
    /// Creates the space of a strip that takes the whole width of a screen.
    ///
    /// - Parameters:
    ///   - frame: Where the strip lies.
    ///   - growth: How far the screen has grown from a narrow to a wide one, from 0 to 1.
    init(across frame: Box, grown growth: Double) {
        typealias Strip = Design.Strip
        self.init(
            frame: frame,
            cursor: frame.middle,
            growth: growth,
            week: Strip.week.value(at: growth),
            weekInQuarter: Strip.weekInQuarter.value(at: growth),
            weekInYear: Strip.weekInYear,
            besideYear: Sides(
                left: Strip.yearLeft.value(at: growth),
                right: Strip.yearRight.value(at: growth),
            ),
            besideDays: Sides(
                left: Strip.daysLeft.value(at: growth),
                right: Strip.daysRight.value(at: growth),
            ),
        )
    }
}
