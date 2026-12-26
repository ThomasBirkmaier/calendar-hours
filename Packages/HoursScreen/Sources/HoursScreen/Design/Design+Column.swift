extension Design {
    /// The days of a week as a column of hours and as a grid of days.
    enum Column {
        /// The space between two weeks, and the widths of a week between which it grows.
        static let sides = 2.0...14
        static let sidesGrow = 8.0...50
        /// The space between two days, and the widths of a week between which it grows.
        static let gap = 0.0...2.5
        static let gapGrows = 12.0...30
        /// A day gives nothing of this height to the space beside it, so a short one stays seen.
        static let leastBlock = 1.0
        /// The corners in the column, and the widths of a week between which they grow.
        static let radius = 1.0...3.5
        static let radiusGrows = 8.0...40
        /// The outline of a day at home.
        static let outline = Line.fine...Line.plain
        /// The widths of a week between which outlines and dots grow.
        static let outlineGrows = 8.0...34

        /// The space above the grid.
        static let gridHead = 10.0
        /// The space between two rows of the grid.
        static let rowGap = 6.0
        static let largestCell = (width: 42.0, height: 34.0)
        static let cellRadius = 9.0
        /// The most that the radius takes of the width of a narrow cell.
        static let roundest = 0.333
        /// In a year of days, a day at home has this part of the height of a day on site.
        static let homeInYear = 0.4
        /// A day off.
        static let dot = 1.9...3.5
        /// A weekday that is not recorded.
        static let smallDot = 1.0
        /// The power by which a day that passes others on its way into the grid is already faint
        /// before it meets them.
        static let passing = 1.5

        /// From here on the grid is as good as open, so that the order of the days in the column
        /// has no say in where they are.
        static let gridIsOpen = 0.99
        /// When days on site come into use or go out of it, the column with the new days comes in
        /// front of the last one, which goes only once the new one is there.
        static let nextComes = 0.0...0.5
        static let lastGoes = 0.5...1

        /// The space on both sides of a bar that stands for a whole week.
        static let barSides = 2.0
        /// The part of the way into days on which the bars go.
        static let barsGo = 0.0...0.5
    }

    /// The line at the target of each week, behind its days.
    enum Target {
        /// The part of the way into days on which it goes.
        static let goes = 0.0...0.45
        /// How far it goes on beside the days of the week that is read, on each side.
        static let ends = 3.0
        /// How near a week is to the cursor while these ends come.
        static let endsCome = 0.7...1
        /// The part of the way to the bar of a year on which the days begin to hide as much of the
        /// line as this wider bar does.
        static let barHides = 0.0...0.2
        /// How high it stands at least above the line on which the columns stand.
        static let lowest = 1.0
        /// The hours to work with which a week begins to have a line and with which it is whole.
        static let comes = 0.0...0.5
    }

    /// The widths of lines, in points.
    ///
    /// Each one is a number of thirds of a point, the pixels of the sharpest screens.
    enum Line {
        /// Between things, around a month or a year, and in scales.
        static let hair = 0.333
        static let fine = 0.667
        /// The outline of a day at home and the hairline of the cursor.
        static let plain = 1.0
        /// The target and its ring.
        static let target = 1.333
        /// What stands for now.
        static let now = 1.667
    }
}
