import Foundation

/// The whole words of a text, no matter how they are written.
struct Words {
    private let words: Set<String>

    init(of text: String) {
        let parts = text.folding(options: .caseInsensitive, locale: nil)
            .split { !$0.isLetter }
            .map(String.init)
        words = Set(parts)
    }

    /// Returns whether at least one of the given words, written in lower case, is among them.
    func contain(anyOf wanted: Set<String>) -> Bool {
        !words.isDisjoint(with: wanted)
    }

    /// Returns whether there are words, and only given ones, which are written in lower case.
    func consist(onlyOf wanted: Set<String>) -> Bool {
        !words.isEmpty && words.isSubset(of: wanted)
    }
}
