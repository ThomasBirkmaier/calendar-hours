public import HoursCore

extension Room {
    /// Everything as it stands with the titles of an other calendar or of the work open.
    ///
    /// Their space is the same for every number of them. So nothing moves when a week with more of
    /// them comes under the cursor or a title opens.
    var events: Heights {
        var heights = narrowed(from: rest.month.top)
        heights.calendars = heights.others + Design.OtherCalendars.head * text
        heights.strip = base - Design.Events.strip.value(at: growth)
        heights.othersEnd = heights.strip
        return heights
    }

    /// Returns where the titles of an other calendar or of the work and their events in a period of
    /// a length stand at one moment.
    ///
    /// The rows go with the line above them, so they never cross it. The dates stand further to the
    /// right with larger text, because the weekdays share the space with them.
    public func eventGrid(_ pose: Pose, in unit: Period.Unit) -> EventGrid {
        typealias Events = Design.Events
        let (heights, columns, open) = (heights(pose), columns(pose), events)
        let head = Events.head * text
        return EventGrid(
            space: Box(
                left: columns.left,
                top: heights.calendars + head,
                width: columns.right - columns.left,
                height: max(heights.strip - heights.calendars - head, 0),
            ),
            dates: columns.left + (unit == .year ? Events.datesInYear : Design.DayTime.date) * text,
            lines: Lines(
                row: Events.row * text,
                line: Events.line * text,
                foot: Design.OtherCalendars.foot * text,
            ),
            whole: open.strip - open.calendars - head,
        )
    }
}
