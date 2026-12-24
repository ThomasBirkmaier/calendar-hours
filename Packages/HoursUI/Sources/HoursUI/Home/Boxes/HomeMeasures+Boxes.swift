import HoursScreen

extension HomeMeasures {
    /// The upper edge of the boxes of the week.
    private static let head = 6.0
    /// How far the boxes of the week reach below the foot of the figure while its days are open,
    /// above the times of day.
    private static let footOfOpen = 15.0
    /// How far they reach below the line of the week when a cause stands there.
    private static let footOfCause = 14.0

    /// Returns the boxes of all figures.
    ///
    /// The boxes of a column touch one another, so no tap falls between two. Without days on site,
    /// each box has the whole width.
    func boxes(of figures: HomeFigures) -> [FigureBox] {
        let hasRate = figures.hasDaysOnSite
        let (week, month, year) = (figures.week, figures.month, figures.year)
        let second = heights.month + heights.row
        return row(week.hours, hasRate ? week.rate : nil, Self.head, foot(of: week))
            + row(month.hours, hasRate ? month.rate : nil, heights.month, second)
            + row(year.hours, hasRate ? year.rate : nil, second, second + heights.row)
    }

    /// Returns the lower edge of the boxes of the week.
    private func foot(of week: WeekPage) -> Double {
        if opening > 0 { return heights.figure + Self.footOfOpen * text }
        if case .cause = week.note { return heights.line + Self.footOfCause }
        return heights.month
    }

    /// Returns the box of the hours and the one of the days on site, if there are any.
    private func row(
        _ hours: HoursFigure,
        _ rate: RateFigure?,
        _ top: Double,
        _ foot: Double,
    ) -> [FigureBox] {
        let end = width - Self.side
        let middle = rate == nil ? end : columns.line
        let first = FigureBox(
            id: hours.step,
            box: box(from: Self.side, to: middle, top: top, foot: foot),
        )
        let second = rate.map { rate in
            FigureBox(id: rate.step, box: box(from: middle, to: end, top: top, foot: foot))
        }
        return [first, second].compactMap(\.self)
    }
}
