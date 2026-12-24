/// A text that can be tapped, together with the sentence that VoiceOver speaks for it.
public struct StepText: Hashable, Sendable {
    /// The text, such as “Today”.
    public let text: String
    /// The sentence, which is clear without anything around it.
    public let spoken: String
    /// What a tap does.
    public let step: Step
}
