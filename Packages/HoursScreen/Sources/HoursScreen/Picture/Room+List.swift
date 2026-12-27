extension Room {
    private typealias List = Design.List

    /// The height for all lines together above the lowest strip.
    private var listSpace: Double {
        let top = narrowed(from: rest.month.top).others + List.head * text
        return base - List.strip - List.foot - top
    }

    /// Returns where the calendars of the list stand, as many as have a place, in the order in
    /// which one reads them.
    ///
    /// When there are more of them, the last place leads to the next ones.
    public func calendarCells(_ pose: Pose) -> [Box] {
        let columns = columns(pose)
        // On the way to another year, a line that has begun has its calendars.
        let count = Int(lines(pose).rounded(.up))
        let first = Box(
            left: columns.left,
            top: heights(pose).others + List.head * text,
            width: columns.right - columns.left,
            height: lineHeight(pose),
        )
        return cells(in: count, first)
    }

    /// Returns where the dot in the colour of a calendar stands in one of these cells, or in one
    /// on a sheet.
    ///
    /// It begins where the cell does and stands in the middle of its height. It is no letter, so it
    /// stays as it is in larger text.
    public func calendarDot(in cell: Box) -> Box {
        Box(
            left: cell.left,
            top: cell.top + (cell.height - List.dot).half,
            width: List.dot,
            height: List.dot,
        )
    }

    /// Returns where the name of a calendar and its hours stand in one of these cells, behind the
    /// dot.
    public func calendarText(in cell: Box) -> Box {
        let left = calendarDot(in: cell).right + List.behindDot
        return Box(left: left, top: cell.top, width: cell.right - left, height: cell.height)
    }

    /// Returns where the name of the period, the other calendars and what leads to the next ones
    /// stand on the sheet, in the order in which one reads them, or none while they stand in one
    /// line.
    ///
    /// On the way they change from one to the other while nothing of them is seen. The lines
    /// between the rows of the days go on between those of the grid. While days on site are open,
    /// the same places say what the signs of the days mean, see `DayKey`.
    public func calendarGrid(_ pose: Pose) -> [Box] {
        typealias Grid = Design.CalendarGrid
        guard arrangementWay(pose).hasPlacesOfSheet else { return [] }
        let place = others(pose)
        let first = Box(
            left: place.left,
            top: place.top,
            width: place.width,
            height: place.height / Double(Grid.rows),
        )
        return cells(in: Grid.rows, first)
    }

    /// Returns the cells of a number of rows, of which the first one has a place and a height.
    private func cells(in rows: Int, _ first: Box) -> [Box] {
        let width = (first.width + List.gap) / Double(List.columns)
        return (0..<(rows * List.columns))
            .map { index in
                let (row, column) = index.quotientAndRemainder(dividingBy: List.columns)
                return Box(
                    left: first.left + Double(column) * width,
                    top: first.top + Double(row) * first.height,
                    width: width - List.gap,
                    height: first.height,
                )
            }
    }

    /// Returns everything as it stands with the list open.
    ///
    /// It depends on how many calendars have events in the year, so nothing moves while the strip
    /// runs through it.
    func list(_ pose: Pose) -> Heights {
        var heights = narrowed(from: rest.month.top)
        heights.calendars = heights.others + Design.OtherCalendars.head * text
        heights.strip = heights.others + List.head * text + lines(pose) * lineHeight(pose)
        heights.strip += List.foot
        heights.othersEnd = heights.strip
        return heights
    }

    /// Returns how many lines have room among those that the calendars need.
    ///
    /// They are no whole number while the strip goes to a year with more or fewer calendars.
    private func lines(_ pose: Pose) -> Double {
        let most = (listSpace / (List.line.lowerBound * text)).rounded(.down)
        return pose.lines.clamped(to: 1...max(most, 1))
    }

    private func lineHeight(_ pose: Pose) -> Double {
        (listSpace / text / lines(pose)).clamped(to: List.line) * text
    }
}
