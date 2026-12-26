/// The title of an event as the calendar holds it.
public struct EventTitle: Hashable, Sendable {
    /// The text of the title.
    public let text: String

    /// What the title means when it is compared with another one.
    var meaning: TitleMeaning {
        TitleMeaning(of: text)
    }

    /// Creates a title from the text that the calendar holds.
    public init(_ text: String) {
        self.text = text
    }

    /// Returns whether another title is the same one, no matter how it is written.
    ///
    /// It reads both texts anew, so a long list is searched for the text itself first.
    public func isSame(as other: Self) -> Bool {
        meaning == other.meaning
    }
}
