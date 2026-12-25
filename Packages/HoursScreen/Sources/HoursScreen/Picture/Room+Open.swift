extension Room {
    /// Everything as it stands with the week open.
    var open: Heights {
        var heights = narrowed(from: daysTop + daysHeight + Design.Open.daysFoot)
        heights.headline = headline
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
    var way: Double { (open.month.top - rest.month.top) / Design.Opening.falling }

    /// Whether each day of a week has its least height when all seven have a row, and its hours
    /// their least width beside its name.
    var fitsDays: Bool {
        let usual = Design.DayTime.usual.length
        return daysHeight >= leastDays && times.length >= usual * Design.DayTime.leastHour
    }

    /// Where the times of day begin and end in the rows of the week that is open in the column.
    var times: ClosedRange<Double> { times(in: Columns(in: leaf, open: 0, onSite: 1)) }

    /// The height of the rows of month and year while the week or a list is open.
    private var periodRow: Double { Design.Open.row.value(at: growth) * text }
    /// The foot of the headline and that of the figure while the week is open.
    private var headline: Double {
        canvas.headline * text + headlineAir
    }
    private var figure: Double { headline + canvas.openFigure * text }
    /// The upper edge of the first day.
    private var daysTop: Double { figure + canvas.openDays * text }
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
        heights.month = RowHeights(
            from: month,
            height: periodRow,
            foot: periodRow.half + Design.Open.rowText * text,
            size: Design.Rest.rowSize,
            text: text,
        )
        heights.year = heights.month.next
        heights.narrowing = 1
        heights.others = heights.year.bottom
        return heights
    }

    /// Returns where the times of day begin and end between the columns of a week.
    func times(in columns: Columns) -> ClosedRange<Double> {
        let start = columns.left + Design.DayTime.head * text
        return start...max(columns.right - Design.DayTime.foot * text, start)
    }

    /// Returns the rows of the days of the open week, of which one can be there only in part.
    func rows(of days: Double) -> DayRows {
        let row = daysHeight / days
        let block = min(Design.Open.block * text, row - Design.Open.blockSides)
        return DayRows(top: daysTop, row: row, block: block)
    }
}
