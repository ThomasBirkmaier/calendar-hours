extension Room {
    /// Returns where the events of a day stand while the week is open: on a sheet around its row,
    /// below the row or above it, where more room is.
    ///
    /// The sheet covers other days only, never the figures of the week or the row of the month.
    ///
    /// - Parameters:
    ///   - row: The row of the day in the opened week, as its `DayPlace` has it.
    ///   - lines: How many lines each event has, with one more entry before them for the reason
    ///     of a day off.
    /// - Returns: The sheet with the place of its events.
    public func sheet(around row: Box, lines: [Int]) -> DaySheet {
        typealias Sheet = Design.DaySheet
        let above = row.top - open.figure - Sheet.head * text
        let below = open.month.top - Design.Open.daysFoot - row.bottom
        let isBelow = below > above
        let room = max(above, below)
        let pad = Sheet.pad * text
        let lengths = Lines(
            row: Sheet.event * text,
            line: Sheet.line * text,
            foot: Design.Text.title.foot * text,
        )
        let seen = lengths.seen(of: lines, in: room - pad)
        // Events that go on take all the room, so that no other day is half covered for them.
        let height = seen < lengths.height(of: lines) ? room : seen + pad
        let top = isBelow ? row.top : row.top - height
        return DaySheet(
            frame: Box(left: row.left, top: top, width: row.width, height: height + row.height),
            events: Box(
                left: times.lowerBound,
                top: isBelow ? row.bottom : top + pad,
                width: size.width - Design.Columns.margin - times.lowerBound,
                height: seen,
            ),
            event: lengths.row,
            line: lengths.line,
        )
    }
}
