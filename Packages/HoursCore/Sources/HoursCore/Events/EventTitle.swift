/// The title of an event as the calendar holds it.
public struct EventTitle: Hashable, Sendable {
    /// The text of the title.
    public let text: String

    /// What the title means when it is compared with a title that the user has selected.
    var meaning: TitleMeaning {
        TitleMeaning(of: text)
    }

    /// Creates a title from the text that the calendar holds.
    public init(_ text: String) {
        self.text = text
    }
}
