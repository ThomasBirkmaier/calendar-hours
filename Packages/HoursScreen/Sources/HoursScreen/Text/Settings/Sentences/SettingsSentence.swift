/// A sentence of the settings, such as “Work is in Office”.
///
/// Some of its words show what is set, and a tap on one opens the question behind it.
public struct SettingsSentence: Hashable, Sendable, Identifiable {
    /// A piece of the sentence.
    public enum Part: Hashable, Sendable {
        /// Words around those that can be tapped.
        ///
        /// VoiceOver leaves them out, because each word to tap has a whole sentence of its own.
        case text(String)
        /// What is set.
        case word(Word)
    }

    /// The question that the sentence answers first, which is behind its last word.
    public let id: Place.Question
    /// The pieces in their order.
    ///
    /// The view sets the spaces between them.
    public let parts: [Part]
}
