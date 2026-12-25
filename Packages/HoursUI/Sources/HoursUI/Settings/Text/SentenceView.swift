import HoursScreen
import SwiftUI

/// A sentence of the settings with its framed words.
struct SentenceView: View {
    /// The sentence.
    let sentence: SettingsSentence
    /// Whether the question of another sentence is open, so that this one steps back.
    let isResting: Bool
    /// Does what a tap asks for.
    let take: (Step) -> Void
    @Environment(\.textScale)
    private var scale
    @Environment(\.isList)
    private var isList

    private var tracking: Double {
        SettingsDesign.Sentence.size * SettingsDesign.Sentence.tracking * scale
    }

    var body: some View {
        if isList {
            WrappingLayout(space: SettingsDesign.Sentence.space * scale) { parts }
        } else {
            HStack(
                alignment: .firstTextBaseline,
                spacing: SettingsDesign.Sentence.space * scale,
            ) { parts }
        }
    }

    private var parts: some View {
        ForEach(Array(sentence.parts.enumerated()), id: \.offset) { _, part in
            switch part {
            case .text(let words): text(words)
            case .word(let word): button(word)
            }
        }
    }

    /// Returns words that only stand around the others.
    ///
    /// In the list each of them can begin a new line.
    private func text(_ words: String) -> some View {
        let pieces = isList ? words.split(separator: " ").map(String.init) : [words]
        return ForEach(Array(pieces.enumerated()), id: \.offset) { _, piece in
            Text(verbatim: piece)
                .tracking(tracking)
                .lettering(SettingsDesign.Sentence.size, .regular, .soft)
                .fixedSize()
        }
        .accessibilityHidden(true)
    }

    /// Returns what is set as a button that opens its question.
    private func button(_ word: SettingsSentence.Word) -> some View {
        Button {
            take(word.step)
        } label: {
            Text(verbatim: word.text).tracking(tracking)
        }
        .buttonStyle(
            FramedWordStyle(
                size: SettingsDesign.Sentence.size,
                look: look(of: word),
                reach: CGSize(
                    width: SettingsDesign.Sentence.wider,
                    height: SettingsDesign.Sentence.higher,
                ),
            )
        )
        .accessibilityLabel(Text(verbatim: word.spoken))
        .accessibilityValue(word.isOpen ? Text("Open") : Text("Closed"))
    }

    private func look(of word: SettingsSentence.Word) -> FramedWordStyle.Look {
        if word.isOpen { return .open }
        if isResting { return .resting }
        return word.isMissing ? .missing : .closed
    }
}
