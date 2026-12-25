import HoursCore

extension Room {
    /// Returns the name of a month or a year above the strip, or its short form, such as “Sep”,
    /// when the whole name would come too near to the hours at the end of its line.
    ///
    /// Only month and year side by side have so little room. In the column the whole name always
    /// stands, and on the sheet nothing stands behind it.
    ///
    /// - Parameters:
    ///   - row: The month or the year.
    ///   - hours: The width of its hours and its target as they are drawn.
    ///   - pose: What is seen.
    ///   - width: Returns the width of a text on one line.
    /// - Returns: The name, which fades when another form takes its place.
    public func title(
        of row: PeriodRow,
        before hours: Double,
        _ pose: Pose,
        width: (String, TextStyle) -> Double,
    ) -> String {
        let (unit, heights) = (row.name.period.unit, heights(pose))
        let place = unit == .month ? heights.month : heights.year
        let isBeside = arrangementWay(pose).page > 0 && place.stacked < 1.0.half
        let columns = columns(pose, of: unit)
        let space = columns.hours - hours - Design.PeriodTitle.gap - columns.left
        let style = TextStyle(size: place.nameSize, weight: .semibold)
        let isWhole = !isBeside || width(row.name.title, style) <= space
        return isWhole ? row.name.title : row.name.shortTitle
    }
}
