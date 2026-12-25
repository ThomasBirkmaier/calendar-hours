/// The numbers of the sheet with the events of a day that only its view needs.
///
/// The sheet itself, the box of the events and the height of the lines come from the room.
enum SheetDesign {
    static let corner = 12.0
    /// How far the line between two days goes over the edge of a row at most.
    static let line = 1.0
    /// From the middle of a line of 13 points to the foot of its text.
    static let foot = 4.6
    /// Between a title and the word that marks a commute.
    static let kind = 6.0
    /// How far the week has to be open, as a part of the whole way, so that its rows rest.
    static let stays = 0.9
    /// When the closing sheet begins to dissolve and how long it takes, as parts of its way back.
    static let goes = 0.5
}
