/// Where the titles of an other calendar or of the work stand, with the events of the open one,
/// below the line that names the calendar.
public struct EventGrid: Hashable, Sendable {
    /// The space for the rows, from the hairline above the first of them down to the strip.
    ///
    /// The titles begin at its left edge, and their hours and the times of the events end at its
    /// right edge.
    public let space: Box
    /// Where the dates end.
    public let dates: Double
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
        let head = head(of: name)
        let height = min(lines.seen(of: counts, in: room(below: name)), space.height - head)
        return Box(
            left: space.left,
            top: space.top + head,
            width: space.width,
            height: max(height, 0),
        )
    }

    /// Returns how far the list is scrolled once a title has opened.
    ///
    /// - Parameters:
    ///   - offset: How far the list is scrolled now.
    ///   - title: From the top of the list to the top of the title.
    ///   - end: From there to the end of its last event.
    ///   - name: How many lines the name of the calendar takes above the rows, or 0.
    /// - Returns: Only as far as needed for the title and all of its events to be in sight. If they
    ///   are higher than the space, the title stands at its top.
    public func offset(
        from offset: Double,
        showing title: Double,
        to end: Double,
        below name: Int,
    ) -> Double {
        max(min(offset, title), min(title, end - room(below: name)))
    }

    /// Returns how high the space for the rows is below the name of the calendar.
    ///
    /// - Parameter name: How many lines the name takes above the rows, or 0.
    /// - Returns: The height once the rows are open.
    public func room(below name: Int) -> Double { whole - head(of: name) }

    private func head(of name: Int) -> Double { name > 0 ? height(ofRow: name) : 0 }
}
