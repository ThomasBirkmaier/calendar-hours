import HoursScreen

extension SettingsSentence {
    /// The words that can be tapped.
    var words: [Word] {
        parts.compactMap { if case .word(let word) = $0 { word } else { nil } }
    }

    /// The word whose question is open, or nil.
    var openWord: Word? { words.first(where: \.isOpen) }

    /// Returns whether a question is behind one of its words.
    func asks(_ question: Place.Question) -> Bool {
        words.contains { $0.step.question == question }
    }
}
