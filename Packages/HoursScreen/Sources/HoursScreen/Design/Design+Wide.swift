extension Design {
    /// The numbers of a wide window, which differ between its two arrangements.
    protocol Wide {
        /// From the upper edge to the top of the figure of the week, and the part of the space left
        /// over that goes there as well.
        static var head: ClosedRange<Double> { get }
        static var air: Double { get }
        static var figure: ClosedRange<Double> { get }
        /// So much larger it is in a tall window.
        static var tallFigure: Double { get }
        /// From the foot of the figure to the bar of the days on site.
        static var line: ClosedRange<Double> { get }
        /// From there to the foot of the times of day.
        static var times: ClosedRange<Double> { get }

        /// The least height of a day, and the most one in a tall window.
        static var leastDay: Double { get }
        static var day: ClosedRange<Double> { get }
        /// From the last day to what stands below it.
        static var daysFoot: ClosedRange<Double> { get }
    }

    /// The days below the figure of the week, and month and year side by side on the strip.
    enum Page: Wide {
        /// The heights of a window between which everything grows, and those from which on the days
        /// and the strip grow once more, because there is more than enough space.
        static let heights = 548.0...892
        static let tall = 892.0...1_348

        static let head = 7.0...18
        static let air = 0.4
        static let figure = 72.0...108
        static let tallFigure = 0.0
        static let line = 13.0...20
        static let times = 35.0...52
        static let leastDay = 22.0
        static let day = 64.0...84
        static let daysFoot = 2.0...8

        /// The widths between which the space beside things grows.
        static let widths = Arrangement.page...Arrangement.sheet
        static let margin = 24.0...32
        /// From the index line to month and year.
        static let besideIndex = 18.0...28
        /// The days on site of the week: their part of the width, and the least and the most of
        /// it.
        static let share = 0.19
        static let shares = 128.0...180
        /// The days on site of the month and of the year, and the space before them.
        static let shareOfPeriod = 64.0...96
        static let gapOfPeriod = 20.0...36
        static let strip = 132.0...244
        /// The part of the rest of the height that the strip takes in a tall window, up to its most
        /// height.
        static let tallStrip = 0.3
        static let mostStrip = 354.0
        /// The row of month and year, and that of the other calendars above it.
        static let row = 62.0...80
        static let others = 32.0...48
        static let rowSize = 17.0...20
    }

    /// The week on the left leaf, and month, year and other calendars on the right one.
    enum Sheet: Wide {
        /// The heights above the strip between which everything grows, and those of a window from
        /// which on the figure, the days and the strip grow once more.
        static let heights = 300.0...540
        static let tall = 908.0...1_348

        static let head = 8.0...30
        static let air = 0.45
        static let figure = 76.0...124
        static let tallFigure = 20.0
        static let line = 14.0...22
        static let times = 38.0...58
        static let leastDay = 24.0
        static let day = 64.0...92
        static let daysFoot = 8.0...26

        /// The widths between which the space beside things grows.
        static let widths = Arrangement.sheet...1_512
        static let margin = 24.0...40
        /// So many margins stand from edge to edge: one on each side of each leaf.
        static let margins = 4.0
        /// The most width of the left leaf, and the width of the right one.
        static let week = 860.0
        static let periods = 330.0...460
        /// The days on site of the week, and those of the month and of the year with the space
        /// before them.
        static let share = 104.0...160
        static let shareOfPeriod = 78.0...112
        static let gapOfPeriod = 28.0...44
        /// The part of the height above the line of the columns that the strip takes without its
        /// head, and between which heights it stays.
        static let strip = 0.335
        static let leastStrip = 178.0
        static let mostStrip = 334.0...394

        /// The sizes of the text of month and year.
        ///
        /// Those of their target and of their days on site are parts of them.
        static let monthName = 20.0
        static let month = 28.0...36
        static let yearName = 18.0
        static let year = 22.0...28
        static let target = 0.62
        static let leastTarget = 17.0
        static let shareSize = 0.8
        /// The height of the name of the year, and the air between it and the hours.
        static let yearHead = 12.0
        static let yearAir = 14.0
        /// The heights of its space between which its texts go up for a line below the bars, and
        /// between which the time with the commute comes down to this line.
        ///
        /// So nothing jumps while an edge of the window moves, and the line has its room first.
        static let raiseOfYear = 86.0...88
        static let lineOfYear = 88.0...90
        /// The days that the year and the other calendars take of a week of five.
        static let daysOfYear = 2.0
        static let daysOfOthers = 3.0
    }

    /// What is the same in both.
    enum Standing {
        /// The line of the columns stands so far above the lower edge, on a whole point.
        static let foot = 60.0
        /// From the hours of the week to its days on site.
        static let gap = 40.0
        /// The size of the text of the days on site.
        static let share = 34.0
        /// From the top of the figure of the week to the foot of the words above the days on site.
        static let words = 11.0
        /// What the target and the difference take beside the hours.
        static let besideFigure = 122.0
        /// The height of a block as a part of its row, and the least and the most of it.
        static let block = 0.62
        static let blocks = 15.0...34

        /// What the strip keeps free above its weeks.
        static let head = 14.0
        /// The width of a week as a part of the height of the strip below that, and the least and
        /// the most of it.
        static let week = 0.22
        static let weeks = 48.0...64
        /// The space on both sides of a year, and on the left of one of days.
        static let besideYear = 24.0
        static let beforeDays = 34.0
        /// The most width of a week in a year, as a part of the width of a week.
        static let weekInYear = 0.75
    }
}
