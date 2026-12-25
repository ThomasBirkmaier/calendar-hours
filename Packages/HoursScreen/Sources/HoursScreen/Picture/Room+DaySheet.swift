extension Room {
    private typealias Sheet = Design.DaySheet

    /// Returns where the events of a day stand while the week is open: on a sheet around its row,
    /// below the row or above it, where more room is.
    ///
    /// The sheet covers other days only, never the figures of the week or the row of the month.
    ///
    /// - Parameters:
    ///   - index: The number of the row, from 0.
    ///   - days: How many days of the week have a row.
    ///   - lines: How many lines each event has, with one more entry before them for the reason
    ///     of a day off.
    /// - Returns: The sheet with the place of its events.
    public func sheet(ofDay index: Int, of days: Int, lines: [Int]) -> DaySheet {
        let opening = opening([Double](repeating: 1, count: days))
        let top = opening.middle(of: index) - opening.row.half
        let bottom = top + opening.row
        let above = top - open.figure - Sheet.head * text
        let below = open.month - Design.Open.daysFoot - bottom
        let isBelow = below > above
        let pad = Sheet.pad * text
        let lengths = Lines(
            row: Sheet.event * text,
            line: Sheet.line * text,
            foot: Sheet.foot * text,
        )
        let room = max(above, below)
        let seen = lengths.seen(of: lines, in: room - pad)
        // Events that go on take all the room, so that no other day is half covered for them.
        let height = seen < lengths.height(of: lines) ? room : seen + pad
        return DaySheet(
            frame: Box(
                left: Sheet.side,
                top: isBelow ? top : top - height,
                width: size.width - Sheet.side - Sheet.side,
                height: height + opening.row,
            ),
            events: Box(
                left: Design.Columns.margin + Sheet.titles,
                top: isBelow ? bottom : top - height + pad,
                width: size.width - Design.Columns.margin - Sheet.titles - Design.Columns.margin,
                height: seen,
            ),
            event: lengths.row,
            line: lengths.line,
        )
    }
}
