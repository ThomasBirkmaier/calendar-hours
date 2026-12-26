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
    /// How far the strip has the form of a wide window, below days that always stand, from 0 to 1.
    let wide: Double
    /// Whether it lies in a window with a title bar.
    let hasTitleBar: Bool
    /// The width of a week while the strip shows a few weeks, and while it shows a quarter.
    let week: Double
    let weekInQuarter: Double
    /// The least and the most width of a week while the strip shows a year.
    let weekInYear: ClosedRange<Double>
    /// The sides of a year of hours, and of one of days with the letters of the weekdays on the
    /// left.
    let besideYear: Sides
    let besideDays: Sides

    /// The numbers of what it stands in.
    var canvas: any Design.Canvas.Type { Room.canvas(hasTitleBar) }

    /// Returns the space on the way to another one of the same window.
    func mixed(with other: Self, _ part: Double) -> Self {
        Self(
            frame: frame,
            cursor: cursor.mixed(with: other.cursor, part),
            growth: growth,
            wide: wide.mixed(with: other.wide, part),
            hasTitleBar: hasTitleBar,
            week: week.mixed(with: other.week, part),
            weekInQuarter: weekInQuarter.mixed(with: other.weekInQuarter, part),
            weekInYear: weekInYear.mixed(with: other.weekInYear, part),
            besideYear: besideYear.mixed(with: other.besideYear, part),
            besideDays: besideDays.mixed(with: other.besideDays, part),
        )
    }
}

extension StripSpace {
    /// Creates the space of a strip that takes the whole width of a screen.
    ///
    /// - Parameters:
    ///   - frame: Where the strip lies.
    ///   - growth: How far the screen has grown from a narrow to a wide one, from 0 to 1.
    ///   - hasTitleBar: Whether it lies in a window with a title bar.
    init(across frame: Box, grown growth: Double, hasTitleBar: Bool) {
        typealias Strip = Design.Strip
        self.init(
            frame: frame,
            cursor: frame.middle,
            growth: growth,
            wide: 0,
            hasTitleBar: hasTitleBar,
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

    /// Creates the space of a strip below days that always stand.
    ///
    /// The higher it is, the wider are its weeks, so a day keeps its shape. A month has weeks of
    /// the same width, so nothing moves when it opens, and those of a year stay clearly narrower.
    ///
    /// - Parameters:
    ///   - frame: Where the strip lies.
    ///   - height: The height from which its weeks have their width.
    ///   - index: The place of the index line.
    ///   - growth: How far the screen has grown from a narrow to a wide one, from 0 to 1.
    init(in frame: Box, as height: Double, on index: Double, grown growth: Double) {
        typealias Standing = Design.Standing
        let week = ((height - Standing.head) * Standing.week).clamped(to: Standing.weeks)
        let side = Standing.besideYear
        self.init(
            frame: frame,
            cursor: index,
            growth: growth,
            wide: 1,
            hasTitleBar: true,
            week: week,
            weekInQuarter: week,
            weekInYear: Design.Strip.weekInYear.lowerBound...week * Standing.weekInYear,
            besideYear: Sides(left: side, right: side),
            besideDays: Sides(left: Standing.beforeDays, right: side),
        )
    }
}
