/// Where the events of an other calendar stand, below the line that names it.
public struct EventGrid: Hashable, Sendable {
    /// The space for the rows, from the hairline above the first of them down to the strip.
    ///
    /// The times end at its right edge.
    public let space: Box
    /// Where the dates end.
    public let dates: Double
    /// Where the titles begin.
    public let titles: Double
    /// With less room than this beside its times, a title that needs more has them below it.
    public let leastTitle: Double
    let lines: Lines
    /// The height of the space as soon as the rows are open, also while they come or go.
    public let whole: Double

    /// The height of a row with one line.
    public var row: Double { lines.row }
    /// From one line of a row to the next one, by which each of them makes the row higher.
    public var line: Double { lines.line }
    /// From the top of a row to the foot of its first line.
    public var foot: Double { lines.firstFoot }

    /// Returns the height of a row with so many lines.
    public func height(ofRow count: Int) -> Double { height(of: [count]) }

    /// Returns the height of rows with so many lines each.
    public func height(of counts: [Int]) -> Double { lines.height(of: counts) }

    /// Returns where the rows are seen and scroll.
    ///
    /// When not all of them have room, the box ends with the foot of a line, which fades out there.
    ///
    /// - Parameters:
    ///   - counts: How many lines each row has, from the first one that is seen at rest.
    ///   - name: How many lines the name of the calendar takes above the rows, or 0 when the line
    ///     of the calendars has room for all of it.
    /// - Returns: The box in which the rows are seen, below the name.
    public func list(of counts: [Int], below name: Int) -> Box {
        let head = name > 0 ? height(ofRow: name) : 0
        let height = min(lines.seen(of: counts, in: whole - head), space.height - head)
        return Box(
            left: space.left,
            top: space.top + head,
            width: space.width,
            height: max(height, 0),
        )
    }
}
