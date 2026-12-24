public import HoursCore

extension Room {
    /// Everything as it stands with the events of an other calendar open.
    ///
    /// Their space is the same for every number of events. So nothing moves when a week with more
    /// of them comes under the cursor.
    var events: Heights {
        typealias Events = Design.Events
        var heights = narrowed(from: rest.month)
        heights.calendars = heights.others + Design.OtherCalendars.head * text
        let top = heights.calendars + Events.head * text
        let space = base - Events.strip.value(at: growth) - top
        let rows = max((space / eventRow - Events.nextRow).rounded(.down), 1) + Events.nextRow
        heights.strip = top + rows * eventRow
        return heights
    }

    private var eventRow: Double { Design.Events.row * text }

    /// Returns where the events of an other calendar in a period of a length stand at one moment.
    ///
    /// The rows go with the line above them, so they never cross it.
    public func eventRows(_ pose: Pose, in unit: Period.Unit) -> EventRows {
        typealias Events = Design.Events
        let (heights, columns) = (heights(pose), columns(pose))
        let top = heights.calendars + Events.head * text
        let isYear = unit == .year
        return EventRows(
            space: Box(
                left: columns.left,
                top: top,
                width: columns.right - columns.left,
                height: heights.strip - top,
            ),
            row: eventRow,
            dates: columns.left + (isYear ? Events.datesInYear : Events.dates),
            titles: columns.left + (isYear ? Events.titlesInYear : Events.titles),
        )
    }

    /// Returns where the sheet with the events of a day lies while the week is open.
    ///
    /// It lies beside the row of this day, on the side where more of the other days are. When it
    /// has no room for all events, they scroll in it.
    ///
    /// - Parameters:
    ///   - index: The number of the row, from 0.
    ///   - days: How many days of the week have a row.
    ///   - lines: How many lines the events take, with one more for the reason of a day off.
    /// - Returns: The box of the sheet, whose times end where the hours of the days do.
    public func sheet(ofDay index: Int, of days: Int, lines: Int) -> Box {
        typealias Sheet = Design.DaySheet
        let opening = opening(days: days)
        let middle = opening.position(of: index, after: 1).level
        let away = opening.block.half + Sheet.gap
        let isBelow = index + index < days
        let room =
            isBelow
            ? open.strip - Sheet.foot - (middle + away)
            : middle - away - (open.figure + Sheet.head * text)
        let height = min((Double(lines) * Sheet.line + Sheet.pad + Sheet.pad) * text, room)
        let left = Design.Columns.margin + Sheet.left
        return Box(
            left: left,
            top: isBelow ? middle + away : middle - away - height,
            width: size.width - Sheet.side - left,
            height: height,
        )
    }
}
