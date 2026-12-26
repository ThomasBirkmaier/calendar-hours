import Foundation

/// What a title means, no matter how it is written.
///
/// Titles that differ only in upper and lower case or in spaces at their ends mean the same.
struct TitleMeaning: Hashable, Sendable {
    /// The text that all titles with this meaning have in common.
    let key: String

    /// The text without what does not count in the alphabet: capital letters, accents and spaces at
    /// its ends.
    var sortedText: String {
        key.folding(options: .diacriticInsensitive, locale: nil)
    }

    init(of text: String) {
        key =
            text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: .caseInsensitive, locale: nil)
    }
}
