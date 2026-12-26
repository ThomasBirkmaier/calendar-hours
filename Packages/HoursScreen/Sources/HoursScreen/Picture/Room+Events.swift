public import HoursCore

extension Room {
    /// Everything as it stands with the events of an other calendar open.
    ///
    /// Their space is the same for every number of events. So nothing moves when a week with more
    /// of them comes under the cursor.
    var events: Heights {
        var heights = narrowed(from: rest.month.top)
        heights.calendars = heights.others + Design.OtherCalendars.head * text
        heights.strip = base - Design.Events.strip.value(at: growth)
        heights.othersEnd = heights.strip
        return heights
    }

    /// Returns where the events of an other calendar in a period of a length stand at one moment.
    ///
    /// The rows go with the line above them, so they never cross it. Dates and titles stand further
    /// apart with larger text, because weekday and date share the space between them.
    public func eventGrid(_ pose: Pose, in unit: Period.Unit) -> EventGrid {
        typealias Events = Design.Events
        let (heights, columns, open) = (heights(pose), columns(pose), events)
        let head = Events.head * text
        let isYear = unit == .year
        return EventGrid(
            space: Box(
                left: columns.left,
                top: heights.calendars + head,
                width: columns.right - columns.left,
                height: max(heights.strip - heights.calendars - head, 0),
            ),
            dates: columns.left + (isYear ? Events.datesInYear : Design.DayTime.date) * text,
            titles: columns.left + (isYear ? Events.titlesInYear : Design.DayTime.head) * text,
            leastTitle: Events.leastTitle * text,
            lines: Lines(
                row: Events.row * text,
                line: Events.line * text,
                foot: Design.OtherCalendars.foot * text,
            ),
            whole: open.strip - open.calendars - head,
        )
    }
}
