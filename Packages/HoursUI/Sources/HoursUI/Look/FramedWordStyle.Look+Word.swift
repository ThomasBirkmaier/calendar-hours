import HoursScreen

extension FramedWordStyle.Look {
    /// Finds how a word of a sentence stands among the others.
    ///
    /// - Parameters:
    ///   - word: The word.
    ///   - isResting: Whether the question of another sentence is open.
    init(of word: SettingsSentence.Word, isResting: Bool) {
        self =
            if word.isOpen {
                .open
            } else if isResting {
                .resting
            } else if word.isQuiet {
                .quiet
            } else {
                word.isMissing ? .missing : .closed
            }
    }
}
