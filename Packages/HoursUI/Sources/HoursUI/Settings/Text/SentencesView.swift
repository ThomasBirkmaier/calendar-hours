import HoursCore
import HoursScreen
import SwiftUI

/// The sentences of the settings from the top to the bottom, with the open question below its
/// sentence and the line that ends the text.
struct SentencesView: View {
    /// What the settings say.
    let page: SettingsPage
    /// The least height of a sentence, in points.
    let line: Double
    /// How the device writes numbers.
    let formats: Formats
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    /// Is told how high the question is and whether it has just been opened, or nil.
    let measure: ((Double, Bool) -> Void)?
    /// Whether nothing has been seen yet.
    @State
    private var isNew = true
    @Environment(\.settingsSizes)
    private var sizes
    @Environment(\.textScale)
    private var scale
    @Environment(\.sentenceBelowPointer)
    private var sentenceBelowPointer
    @Environment(\.questionOfFigure)
    private var questionOfFigure

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let introduction = page.introduction {
                Text(verbatim: introduction)
                    .lettering(sizes.name, .regular, .soft)
                    .minimumScaleFactor(SettingsDesign.Text.least)
                    .frame(minHeight: sizes.introduction * scale)
            }
            ForEach(Array(page.sentences.enumerated()), id: \.element.id) { place, sentence in
                if ![.goal, .others].contains(sentence.id) { part(sentence, at: place) }
            }
            slot(of: .goal)
            slot(of: .others)
            if !page.links.isEmpty {
                SettingsLinks(links: page.links, take: take)
                    .modifier(Arriving(after: delay(of: page.sentences.count)))
            }
        }
        .onAppear { isNew = false }
    }

    /// Returns the place of a sentence that a choice brings and takes away.
    private func slot(of id: SettingsSentence.ID) -> some View {
        let place = page.sentences.firstIndex { $0.id == id }
        return SentenceSlot(isThere: place != nil) {
            if let place { part(page.sentences[place], at: place) }
        }
    }

    /// Returns a sentence with the places of its questions below it.
    private func part(_ sentence: SettingsSentence, at place: Int) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            line(sentence, isResting: isResting(sentence, at: place))
                .frame(maxWidth: .infinity, minHeight: line, alignment: .leading)
                .onHover { isOver in point(at: sentence, isOver) }
                .modifier(Arriving(after: delay(of: place)))
                .id(SentencePlace(sentence: sentence.id))
            ForEach(sentence.words, id: \.step) { word in
                QuestionSlot(
                    question: word.isOpen ? page.question : nil,
                    formats: formats,
                    take: take,
                    measure: measure,
                )
            }
        }
    }

    @ViewBuilder
    private func line(_ sentence: SettingsSentence, isResting: Bool) -> some View {
        if sentence.id == .calendars(.commute) {
            ChangingSentence(sentence: sentence, isResting: isResting) { take(.step($0)) }
        } else {
            SentenceView(
                sentence: sentence,
                isResting: isResting,
                take: { take(.step($0)) },
                place: nil,
            )
        }
    }

    /// Returns whether a sentence steps back, because the question of another one is open or below
    /// the pointer with its figure.
    private func isResting(_ sentence: SettingsSentence, at place: Int) -> Bool {
        guard page.openPlace == nil, let questionOfFigure else { return page.isResting(place) }
        return !sentence.asks(questionOfFigure)
    }

    /// Notes whether the pointer lies on a sentence.
    ///
    /// It can be on the next one before it has left this one.
    private func point(at sentence: SettingsSentence, _ isOver: Bool) {
        guard let pointed = sentenceBelowPointer else { return }
        if isOver || pointed.wrappedValue == sentence.id {
            pointed.wrappedValue = isOver ? sentence.id : nil
        }
    }

    /// Returns how long a sentence, or the line behind the last one, waits before it comes, or nil
    /// when it is there with the others.
    private func delay(of place: Int) -> Double? {
        // A sentence that a choice brings later has a way of its own.
        guard isNew, page.introduction != nil else { return nil }
        return SettingsDesign.FirstStart.delay + SettingsDesign.FirstStart.step * Double(place)
    }
}
