import CoreGraphics
import HoursScreen
import SwiftUI

/// A sentence of the settings with its framed words.
struct SentenceView: View {
    private typealias Design = SettingsDesign.Sentence

    /// The sentence.
    let sentence: SettingsSentence
    /// Whether the question of another sentence is open, so that this one steps back.
    let isResting: Bool
    /// Does what a tap asks for.
    let take: (Step) -> Void
    /// Is told where the framed word stands by the sentence that draws its frame, or nil.
    let place: ((WordPlace) -> Void)?
    @Environment(\.settingsSizes)
    private var sizes
    @Environment(\.textScale)
    private var scale
    @Environment(\.isList)
    private var isList

    var body: some View {
        if isList {
            WrappingLayout(space: Design.space * scale) { parts(of: sizes.sentence) }
        } else {
            // A long sentence gets smaller as a whole.
            ViewThatFits(in: .horizontal) {
                line(1)
                line(Design.less)
                line(Design.small)
                line(Design.least)
            }
        }
    }

    /// Returns the sentence in a line, at a part of its size.
    private func line(_ part: Double) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Design.space * scale * part) {
            parts(of: sizes.sentence * part)
        }
    }

    private func parts(of size: Double) -> some View {
        ForEach(Array(sentence.parts.enumerated()), id: \.offset) { _, part in
            switch part {
            case .text(let words): text(words, size)
            case .word(let word): button(word, size)
            }
        }
    }

    /// Returns words that only stand around the others.
    ///
    /// In the list each of them can begin a new line.
    private func text(_ words: String, _ size: Double) -> some View {
        let pieces = isList ? words.split(separator: " ").map(String.init) : [words]
        return ForEach(Array(pieces.enumerated()), id: \.offset) { _, piece in
            Text(verbatim: piece)
                .tracking(size * Design.tracking * scale)
                .lettering(size, .regular, .soft)
                .fixedSize()
        }
        // A tap beside the choices closes the question, on these words as well.
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Returns what is set as a button that opens its question.
    private func button(_ word: SettingsSentence.Word, _ size: Double) -> some View {
        Button {
            take(word.step)
        } label: {
            Text(verbatim: word.text).tracking(size * Design.tracking * scale)
        }
        .buttonStyle(
            FramedWordStyle(
                size: size,
                look: .init(of: word, isResting: isResting),
                isLight: word.isQuiet && !word.isOpen,
                isFrameApart: place != nil,
                reach: CGSize(width: Design.wider, height: Design.higher),
            )
        )
        .onGeometryChange(for: CGRect.self) { area in
            area.frame(in: .named(WordPlace.area))
        } action: { box in
            place?(WordPlace(isQuiet: word.isQuiet, box: box))
        }
        .answersKeys(.step(word.step), isSeen: true) { take(word.step) }
        .accessibilityLabel(Text(verbatim: word.spoken))
        .accessibilityValue(
            Text(verbatim: SpokenHome.Element.Disclosure.of(isOpen: word.isOpen).words)
        )
    }
}
