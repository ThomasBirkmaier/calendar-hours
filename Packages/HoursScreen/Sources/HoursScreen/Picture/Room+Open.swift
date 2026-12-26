extension Room {
    /// Whether each day of a week has its least height when all seven have a row, and its hours
    /// their least width beside its name.
    var fitsDays: Bool {
        let usual = Design.DayTime.usual.length
        return daysHeight >= leastDays && timesWidth >= usual * Design.DayTime.leastHour
    }

    /// Where the times of day begin and end in the rows of the open week.
    var times: ClosedRange<Double> {
        let start = Design.Columns.margin + Design.DayTime.head * text
        return start...(start + timesWidth)
    }
    private var timesWidth: Double {
        let margins = Design.Columns.margin + Design.Columns.margin
        return size.width - margins - (Design.DayTime.head + Design.DayTime.foot) * text
    }

    /// The height of the rows of month and year while the week or a list is open.
    private var periodRow: Double { Design.Open.row.value(at: growth) * text }
    /// The foot of the figure while the week is open.
    private var figure: Double {
        (Design.Rest.headline + Design.Open.figureHead) * text + headlineAir
    }
    /// The height of all days together.
    ///
    /// It is the same for every week. So nothing moves when a week with more days comes under the
    /// cursor while a finger holds the strip. It is also the same without days on site, because the
    /// strip gives the line of the time with the commute.
    private var daysHeight: Double {
        let strip = base - Design.Open.strip.value(at: growth)
        let rows = periodRow + periodRow
        let room = strip - rows - Design.Open.daysFoot - daysTop(onSite: 0)
        let days = Double(Design.Open.workingDays) * Design.Open.day.value(at: growth)
        return min(room, max(days, leastDays))
    }
    /// The height of seven days with the least height.
    private var leastDays: Double { Double(Design.Open.days) * Design.Open.leastDay * text }

    /// Returns everything as it stands with the week open.
    func open(onSite: Double) -> Heights {
        let days = daysTop(onSite: onSite) + daysHeight
        var heights = narrowed(from: days + Design.Open.daysFoot)
        heights.figure = figure
        heights.figureSize = Design.Open.figure * text
        heights.targetSize = Design.Open.target * text
        heights.strip = heights.others
        heights.centerCalendars()
        return heights
    }

    /// Returns how far a finger moves until the week is open.
    ///
    /// The row of the month stays under the finger on the first part of this way.
    func way(onSite: Double) -> Double {
        (open(onSite: onSite).month - rest.month) / Design.Opening.falling
    }

    /// Returns the upper edge of the first day.
    private func daysTop(onSite: Double) -> Double {
        figure + Design.Open.daysHead * text + heightOfCommute(onSite: onSite)
    }

    /// Returns the foot of the times of day between the figures and the first day.
    func footOfTimes(onSite: Double) -> Double {
        figure + Design.DayScale.foot * text + heightOfCommute(onSite: onSite)
    }

    /// Returns everything at rest except for month and year: their rows begin at a height and are
    /// so narrow that a list has room below them.
    func narrowed(from month: Double) -> Heights {
        var heights = rest
        heights.month = month
        heights.row = periodRow
        heights.rowText = periodRow.half + Design.Open.rowText * text
        heights.narrowing = 1
        heights.year = month + periodRow
        heights.others = heights.year + periodRow
        return heights
    }

    /// Returns how the days come loose while the week opens, each with a part of a row from 0 to 1.
    func opening(_ days: [Double], onSite: Double) -> WeekOpening {
        let row = daysHeight / days.reduce(0, +)
        let block = min(Design.Open.block * text, row - Design.Open.blockSides)
        return WeekOpening(
            line: rest.line,
            top: daysTop(onSite: onSite),
            row: row,
            days: days,
            block: block,
            clear: max(Design.DayLine.block * text, block) + Design.Opening.gap,
        )
    }
}
