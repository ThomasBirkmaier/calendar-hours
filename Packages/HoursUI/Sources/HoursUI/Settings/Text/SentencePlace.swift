import HoursScreen

/// The name of a sentence for a list that scrolls to it.
struct SentencePlace: Hashable {
    /// The sentence, which keeps its name when one above it comes or goes.
    let sentence: SettingsSentence.ID
}
