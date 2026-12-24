/// Where the events of an other calendar stand, below the line that names it.
public struct EventRows: Hashable, Sendable {
    /// The space in which the rows scroll, from the first of them down to the strip.
    ///
    /// The times end at its right edge.
    public let space: Box
    /// The height of a row, which holds one event with a title of one line.
    public let row: Double
    /// Where the dates end.
    public let dates: Double
    /// Where the titles begin.
    public let titles: Double
}
