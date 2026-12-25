import HoursCore

/// What stands in the row of a month or a year, in forms for the room that it has there.
///
/// Only month and year side by side have so little room. In the column everything stands in full,
/// and on the sheet nothing stands behind the name.
extension Room {
    private typealias Title = Design.PeriodTitle

    /// Returns the name of a month or a year above the strip, or its short form, such as “Sep”,
    /// when the whole name would come too near to the hours at the end of its line.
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
        let name = row.name
        guard let line = line(of: row, pose) else { return name.title }
        let isWhole = width(name.title, line.style) + hours <= line.space
        return isWhole ? name.title : name.shortTitle
    }

    /// Returns the part of their size in which the hours and the target of a month or a year are
    /// drawn, so that they stay clear of the shortest form of its name.
    ///
    /// - Parameters:
    ///   - hours: Their width in their whole size.
    ///   - row: The month or the year.
    ///   - pose: What is seen.
    ///   - width: Returns the width of a text on one line.
    /// - Returns: A part of at most 1, which goes to 1 while the hours go below the name.
    public func size(
        ofHours hours: Double,
        behind row: PeriodRow,
        _ pose: Pose,
        width: (String, TextStyle) -> Double,
    ) -> Double {
        guard let line = line(of: row, pose) else { return 1 }
        let part = (line.space - width(row.name.shortTitle, line.style)) / max(hours, 1)
        return min(part, 1).mixed(with: 1, pose.shareAbove.part(of: Title.hoursGoDown))
    }

    /// Returns the days that a month still needs in words, or in their short form, such as “10
    /// more”, when the words would touch the frame around the open days on site.
    ///
    /// - Parameters:
    ///   - remaining: The days, which end where the days on site end.
    ///   - pose: What is seen.
    ///   - width: Returns the width of a text on one line.
    /// - Returns: The words, which fade when another form takes their place.
    public func text(
        of remaining: RemainingDays,
        _ pose: Pose,
        width: (String, TextStyle) -> Double,
    ) -> String {
        guard arrangementWay(pose).page > 0 else { return remaining.text }
        let columns = columns(pose, of: .month)
        let space = columns.shareEnd - columns.line - Title.noteAir
        return width(remaining.text, Title.note) <= space ? remaining.text : remaining.shortText
    }

    /// Returns the line that the name of a row shares with its hours, or nil where they stand on
    /// two lines, and in the column, where they always have room.
    ///
    /// It has the space for both without the least one between them, and the style of the name.
    private func line(
        of row: PeriodRow,
        _ pose: Pose,
    ) -> (space: Double, style: TextStyle)? {
        let (unit, heights) = (row.name.period.unit, heights(pose))
        let place = unit == .month ? heights.month : heights.year
        guard arrangementWay(pose).page > 0, place.stacked < 1.0.half,
            pose.shareAbove < Title.hoursGoDown.upperBound
        else { return nil }
        let columns = columns(pose, of: unit)
        return (
            columns.hours - columns.left - Title.gap,
            TextStyle(size: place.nameSize, weight: .semibold),
        )
    }
}
