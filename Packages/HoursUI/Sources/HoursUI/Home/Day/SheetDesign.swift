/// The numbers of the sheet with the events of a day that only its view needs.
///
/// The sheet itself, the box of the events and the height of the lines come from the room.
enum SheetDesign {
    static let corner = 12.0
    /// How far the line between two days goes over the edge of a row at most.
    static let line = 1.0
    /// From the middle of a line of 13 points to the foot of its text.
    static let foot = 4.6
    /// The least space between a title and the times behind it.
    static let gap = 14.0
    /// Between a title and the word that marks a commute.
    static let kind = 6.0
    /// How much of the events dissolves at the foot where they go on.
    static let fade = 14.0
}
