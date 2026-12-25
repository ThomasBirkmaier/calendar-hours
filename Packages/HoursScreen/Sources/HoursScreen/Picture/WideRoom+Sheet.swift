extension WideRoom {
    /// Creates the two leaves: the week on the left one, month, year and the other calendars on the
    /// right one, where they stand on the lines between the days of a week of five.
    init(sheetIn size: Size) {
        typealias Sheet = Design.Sheet
        let breadth = size.width.part(of: Sheet.widths)
        let tallness = size.height.part(of: Sheet.tall)
        let margin = Sheet.margin.value(at: breadth)
        let periods = Sheet.periods.value(at: breadth)
        let width = min(size.width - margin * Sheet.margins - periods, Sheet.week)
        // Both stand in the middle once the week has all the width that it can use.
        let left = (size.width - width - periods).half - margin
        week = Leaf(
            left: left,
            right: left + width,
            share: Sheet.share.value(at: breadth),
            gap: Design.Standing.gap,
        )
        index = (week.right + margin).rounded()
        month = Leaf(
            left: index + margin,
            right: index + margin + periods,
            share: Sheet.shareOfPeriod.value(at: breadth),
            gap: Sheet.gapOfPeriod.value(at: breadth),
        )
        year = month
        let base = Self.base(in: size.height)
        let most = Sheet.mostStrip.value(at: tallness)
        let high = Design.Standing.head + base * Sheet.strip
        let strip = base - high.clamped(to: Sheet.leastStrip...most)
        let growth = strip.part(of: Sheet.heights)
        days = WideWeek(Sheet.self, in: week, until: strip, grown: growth, tallness)
        let day = days.rows(of: Double(Design.Open.workingDays)).row
        let others = days.top + day * Sheet.daysOfYear
        heights = Heights(
            days,
            month: RowHeights(monthBeside: days, size: Sheet.month.value(at: growth)),
            year: RowHeights(yearFrom: days.top, day, size: Sheet.year.value(at: growth)),
            others: others...others + day * Sheet.daysOfOthers,
            calendars: others + day.half + Design.OtherCalendars.foot,
            strip: strip...base,
        )
    }
}

extension RowHeights {
    private typealias Sheet = Design.Sheet

    /// Creates the month on the lines of the week: its name with the words above the days on site,
    /// its hours with those of the week, and its bars with the bar of the week.
    init(monthBeside week: WideWeek, size: Double) {
        typealias Frame = Design.WideFrame
        self.init(
            from: week.headline - Frame.head...week.line + Frame.foot,
            name: week.headline,
            figure: week.figure,
            bar: week.line,
            nameSize: Sheet.monthName,
            size: size,
        )
    }

    /// Creates the year in the middle of the first two days.
    init(yearFrom top: Double, _ day: Double, size: Double) {
        let digits = size * Design.Rest.digit
        let height = Sheet.yearHead + Sheet.yearAir + digits + Design.Row.line
        let bar = top + day + height.half
        let figure = bar - Design.Row.line
        self.init(
            from: top...top + day * Sheet.daysOfYear,
            name: figure - digits - Sheet.yearAir,
            figure: figure,
            bar: bar,
            nameSize: Sheet.yearName,
            size: size,
        )
    }

    /// Creates a period whose name stands above its hours, with all heights of the window.
    private init(
        from space: ClosedRange<Double>,
        name: Double,
        figure: Double,
        bar: Double,
        nameSize: Double,
        size: Double,
    ) {
        self.init(
            top: space.lowerBound,
            height: space.upperBound - space.lowerBound,
            name: name - space.lowerBound,
            figure: figure - space.lowerBound,
            bar: bar - space.lowerBound,
            note: name - space.lowerBound,
            nameSize: nameSize,
            figureSize: size,
            targetSize: max(size * Sheet.target, Sheet.leastTarget),
            shareSize: size * Sheet.shareSize,
            stacked: 1,
        )
    }
}
