public import Foundation

/// A text of the picture and the room that it has.
public struct Label: Hashable, Sendable {
    /// Where the text stands in its room.
    public enum Side: Hashable, Sendable {
        /// At the left edge.
        case leading
        /// In the middle.
        case center
    }

    /// The same text in ever shorter forms.
    ///
    /// The first one that fits into the room is drawn, and none when all are too long. The width
    /// of a text is known only where it is drawn.
    public let texts: [String]
    /// The room.
    ///
    /// No other label of the same picture has a part of it.
    public let room: CGRect
    /// Where the text stands in the room.
    public let side: Side

    init(texts: [String], room: CGRect, _ side: Side) {
        self.texts = texts
        self.room = room
        self.side = side
    }
}
