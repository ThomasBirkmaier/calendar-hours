/// The numbers of the events of an other calendar that only their view needs.
///
/// The space for them, the columns and the height of the rows come from the room.
enum EventDesign {
    /// Between a title and the times behind it, in points.
    static let gap = 14.0
    /// How much of the list dissolves at its foot where it goes on.
    static let fade = 14.0
    /// How long the list of a month or a year takes to follow the cursor, in seconds.
    static let follows = 0.42
    /// The part of the way on which the first row comes, how much later each other one does, and
    /// the last row that waits for the one before it, counted from 0.
    static let comes = 0.3...0.62
    static let apart = 0.05
    static let lastApart = 6
}
