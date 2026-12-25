import HoursScreen

extension Session {
    /// Returns the day of the opened week whose events are open, or nil when none is, or when
    /// a finger has begun to close the week.
    ///
    /// - Parameters:
    ///   - figures: What the home screen says.
    ///   - week: The days of the week and where they stand.
    ///   - measures: Where everything stands.
    /// - Returns: The day and its sheet.
    func openDay(
        of figures: HomeFigures,
        in week: WeekDrawing,
        _ measures: HomeMeasures,
    ) -> OpenDay? {
        OpenDay(of: figures, in: week.rows, measures, screen.room, widths)
    }
}
