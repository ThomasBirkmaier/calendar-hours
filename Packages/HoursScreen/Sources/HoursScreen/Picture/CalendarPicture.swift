/// Draws the hours of one calendar: a block for each week that stands on the line of the columns.
struct CalendarPicture {
    let weeks: ChangingWeeks<CalendarHours>
    let scale: StripScale

    /// Returns the block of a week, or nil when the calendar has no hours in it.
    ///
    /// It grows out of the line of the columns as the calendar comes and sinks back as it goes.
    func block(of number: Int, _ nearness: Nearness) -> Mark? {
        let height = height(of: number) * scale.pose.calendars.whole * scale.pose.calendar
        guard height > 0 else { return nil }
        // In a year, one pixel more or less would be seen among so many blocks.
        let width = scale.pixels.width(scale.columnWidth)
        let box = Box(
            left: scale.middle(of: number) - width.half,
            top: scale.base - height,
            width: width,
            height: height,
        )
        let corners = Corners(upper: Design.Calendar.radius, lower: 0)
        let block = Mark.Block(box: box, corners: corners, outline: nil)
        return Mark(form: .block(block), tone: .siteAway, opacity: scale.pose.calendar)
            .turned(to: .soft, nearness.week(number))
    }

    /// Returns how high the block of a week is once the calendar has come, or 0 for a week without
    /// hours.
    func height(of number: Int) -> Double {
        let most = max(scale.frame.height - Design.Calendar.head, 0)
        return (weeks[number]?.sum(in: scale.pose.calendars) ?? 0) * most
            / (scale.pose.calendarHours * Design.Calendar.spare)
    }
}
