/// A text together with the sentence that VoiceOver speaks for it.
public struct SpokenText: Hashable, Sendable {
    /// The text, such as “+1.5”.
    public let text: String
    /// The sentence, which is clear without anything around it.
    public let spoken: String
}
