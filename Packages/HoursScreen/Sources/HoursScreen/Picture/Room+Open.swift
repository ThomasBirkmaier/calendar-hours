extension Room {
    /// The least height of the row of a day.
    var leastRow: Double { Design.Open.leastDay * text }

    /// The height of the rows of month and year while the week is open.
    private var periodRow: Double { Design.Open.row.value(at: growth) * text }
    /// The foot of the figure while the week is open.
    private var figure: Double {
        (Design.Rest.headline + Design.Open.figureHead) * text + headlineAir
    }
    /// The upper edge of the first day.
    private var daysTop: Double { figure + Design.Open.daysHead * text }

    /// Returns everything as it stands with the week open and a row for each of its days.
    func open(days: Int) -> Heights {
        let month = daysTop + Double(days) * rowHeight(for: days) + Design.Open.daysFoot
        let foot = month + periodRow + periodRow
        return Heights(
            figure: figure,
            figureSize: Design.Open.figure * text,
            line: rest.line,
            month: month,
            row: periodRow,
            others: foot,
            strip: foot,
        )
    }

    /// Returns the height of the row of a day when so many of them have one.
    func rowHeight(for days: Int) -> Double {
        let strip = base - Design.Open.strip.value(at: growth)
        let room = strip - (periodRow + periodRow) - Design.Open.daysFoot - daysTop
        let most =
            days > Design.Open.workingDays
            ? Design.Open.dayWithWeekend : Design.Open.day.value(at: growth)
        return min(room / Double(days), max(most, leastRow))
    }

    /// Returns how the days come loose while the week opens.
    public func opening(days: Int) -> WeekOpening {
        let row = rowHeight(for: days)
        return WeekOpening(
            line: rest.line,
            top: daysTop,
            row: row,
            count: days,
            block: min(Design.Open.block * text, row - Design.Open.blockSides),
        )
    }

    /// Returns how far a finger moves until the week is open.
    ///
    /// The row of the month stays under the finger on the first part of this way.
    func way(days: Int) -> Double {
        (open(days: days).month - rest.month) / Design.Opening.falling
    }
}
