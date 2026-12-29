/// What can rest on a sentence of the settings, or on a figure whose click opens one.
///
/// The first of those that do says what is read.
enum QuestionPointer: CaseIterable {
    /// The pointer, on the sentence itself.
    case sentence
    /// The pointer, on a figure.
    case figure
    /// The focus, while the person goes by keys.
    case keys
}
