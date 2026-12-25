/// Words that can be tapped, together with what VoiceOver speaks for them.
public struct TapText: Hashable, Sendable {
    /// The words, such as “Today”.
    ///
    /// A sign may stand for them where they need too much room.
    public let text: String
    /// What VoiceOver speaks, such as “Go to Today”.
    public let spoken: String
    /// What a tap does, or nil as long as there is nothing to do.
    public let tap: Tap?
}

extension TapText {
    /// Creates words that are spoken as they are shown.
    init(_ words: String, _ tap: Tap?) {
        self.init(text: words, spoken: words, tap: tap)
    }
}
