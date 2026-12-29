/// How far each part of the picture has given way to the settings, from 0 to 1.
public struct SettingsWay: Hashable, Sendable {
    /// How far the week has become a plain line without its days, as it does in the column.
    public let week: Double
    /// How far month and year have become low rows, as they do in the column and in a sheet.
    public let periods: Double
    /// How far the days of the week are pressed together, as they are in a page.
    public let days: Double

    /// How much is seen of what goes from the week as soon as it becomes a line: its rest and its
    /// note.
    var besideLine: Double { 1 - week.part(of: Design.WeekChange.goesForSettings) }

    /// Creates the way of a pose in an arrangement.
    init(_ pose: Pose, _ way: ArrangementWay) {
        let settings = pose.settings.clamped(to: 0...1)
        let inColumn = 1 - way.rows
        week = settings * inColumn
        periods = settings * max(inColumn, way.toSheet)
        days = settings * way.rows * (1 - way.toSheet)
    }
}
