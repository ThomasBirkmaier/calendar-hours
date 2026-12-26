import HoursCore

extension OtherCalendars {
    /// The calendars that have a place on the sheet, on the page to which the person has turned, or
    /// nil without any.
    ///
    /// The first place belongs to the name of the period and, when not all calendars have one, the
    /// last to the number of the others. See `Room.calendarGrid(_:)`.
    public var grid: Line? {
        page { $0.figures.count + ($0.left > 0 ? 1 : 0) < Design.CalendarGrid.places }
    }

    /// Returns the calendars that stand side by side on the page to which the person has turned, or
    /// nil without any.
    ///
    /// Behind the last page the first one comes again. The pages are the same whatever is open, so
    /// a calendar keeps its place when it opens. One that is open and belongs to another page takes
    /// the first place, and the last calendar goes.
    ///
    /// - Parameter fits: Whether all of a line has room. One calendar stands there in any case.
    /// - Returns: The longest line that has room.
    public func page(where fits: (Line) -> Bool) -> Line? {
        guard !all.isEmpty else { return nil }
        let turns = turns ?? 0
        var starts = [0]
        while starts.count <= turns {
            let last = starts[starts.count - 1]
            let next = last + longestLine(from: last, keeping: nil, where: fits).figures.count
            guard next < all.count else { break }
            starts.append(next)
        }
        return longestLine(
            from: starts[turns % starts.count],
            keeping: all.first(where: \.isOpen),
            where: fits,
        )
    }

    private func longestLine(
        from start: Int,
        keeping open: OtherCalendarFigure?,
        where fits: (Line) -> Bool,
    ) -> Line {
        let line = { (end: Int) in
            Line(
                start..<end,
                of: all,
                keeping: open,
                name.period.unit,
                formats,
                isPage: turns != nil,
            )
        }
        let least = start + 1
        let longer = (least...all.count).reversed().lazy.map(line)
        return longer.first(where: fits) ?? line(least)
    }
}
