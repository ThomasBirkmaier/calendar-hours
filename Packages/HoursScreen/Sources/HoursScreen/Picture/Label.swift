/// A text of the picture and the room that it has.
public struct Label: Hashable, Sendable {
    /// Where the text stands in its room.
    public enum Side: Hashable, Sendable {
        /// At the left edge.
        case leading
        /// In the middle.
        case center
        /// At the right edge.
        case trailing
    }

    /// The same text in ever shorter forms.
    ///
    /// The first one that fits into the room is drawn, and none when all are too long. The width
    /// of a text is known only where it is drawn.
    public let texts: [String]
    /// How the text is written.
    public let style: TextStyle
    /// The room.
    ///
    /// At rest, no other label that is seen has a part of it. The dates of a grid can run into the
    /// letters of the weekdays, but there the strip has faded away.
    public let room: Box
    /// Where the text stands in the room.
    public let side: Side

    init(texts: [String], _ style: TextStyle, room: Box, _ side: Side) {
        self.texts = texts
        self.style = style
        self.room = room
        self.side = side
    }
}
