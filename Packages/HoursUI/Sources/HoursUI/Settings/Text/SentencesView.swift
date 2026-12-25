import HoursScreen
import SwiftUI

/// The sentences of the settings from the top to the bottom, with the open question below its
/// sentence.
struct SentencesView: View {
    /// What the settings say.
    let page: SettingsPage
    /// The least height of a sentence, in points.
    let line: Double
    /// How the device writes numbers.
    let formats: Formats
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    /// Is told how high the question is, whenever that changes, or nil.
    let measure: ((Double) -> Void)?
    @Environment(\.textScale)
    private var scale

    var body: some View {
        let (isFirst, openPlace) = (page.introduction != nil, page.openPlace)
        VStack(alignment: .leading, spacing: 0) {
            if let introduction = page.introduction {
                Text(verbatim: introduction)
                    .lettering(HomeDesign.Size.name, .regular, .soft)
                    .minimumScaleFactor(SettingsDesign.Text.least)
                    .frame(minHeight: SettingsDesign.Text.introduction * scale)
            }
            ForEach(Array(page.sentences.enumerated()), id: \.offset) { place, sentence in
                SentenceView(
                    sentence: sentence,
                    isResting: openPlace.map { $0 != place } ?? false,
                ) { take(.step($0)) }
                .frame(maxWidth: .infinity, minHeight: line, alignment: .leading)
                .modifier(Arriving(place: isFirst ? place : nil))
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
    }
}
