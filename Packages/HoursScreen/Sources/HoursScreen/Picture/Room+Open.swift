extension Room {
    /// Everything as it stands with the week open.
    var open: Heights {
        var heights = narrowed(from: daysTop + daysHeight + Design.Open.daysFoot)
        heights.figure = figure
        heights.figureSize = Design.Open.figure * text
        heights.targetSize = Design.Open.target * text
        heights.strip = heights.others
        heights.centerCalendars()
        return heights
    }

    /// How far a finger moves until the week is open.
    ///
    /// The row of the month stays under the finger on the first part of this way.
    var way: Double { (open.month - rest.month) / Design.Opening.falling }

    /// Whether each day of a week has its least height when all seven have a row.
    var fitsDays: Bool { daysHeight >= leastDays }

    /// The height of the rows of month and year while the week or a list is open.
    private var periodRow: Double { Design.Open.row.value(at: growth) * text }
    /// The foot of the figure while the week is open.
    private var figure: Double {
        (Design.Rest.headline + Design.Open.figureHead) * text + headlineAir
    }
    /// The upper edge of the first day.
    private var daysTop: Double { figure + Design.Open.daysHead * text }
    /// The height of all days together.
    ///
    /// It is the same for every week. So nothing moves when a week with more days comes under the
    /// cursor while a finger holds the strip.
    private var daysHeight: Double {
        let strip = base - Design.Open.strip.value(at: growth)
        let room = strip - (periodRow + periodRow) - Design.Open.daysFoot - daysTop
        let days = Double(Design.Open.workingDays) * Design.Open.day.value(at: growth)
        return min(room, max(days, leastDays))
    }
    /// The height of seven days with the least height.
    private var leastDays: Double { Double(Design.Open.days) * Design.Open.leastDay * text }

    /// Returns everything at rest except for month and year: their rows begin at a height and are
    /// so narrow that a list has room below them.
    func narrowed(from month: Double) -> Heights {
        var heights = rest
        heights.month = month
        heights.row = periodRow
        heights.rowText = periodRow.half + Design.Open.rowText * text
        heights.others = month + periodRow + periodRow
        return heights
    }

    /// Returns how so many days come loose while the week opens.
    ///
    /// Five days have a row, and each day with work at the weekend has one more.
    public func opening(days: Int) -> WeekOpening {
        let row = daysHeight / Double(days)
        return WeekOpening(
            line: rest.line,
            top: daysTop,
            row: row,
            count: days,
            block: min(Design.Open.block * text, row - Design.Open.blockSides),
        )
    }
}
