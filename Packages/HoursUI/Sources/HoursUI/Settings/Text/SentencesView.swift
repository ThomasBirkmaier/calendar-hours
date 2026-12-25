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
    /// Is told how high the question is and whether it has just been opened, or nil.
    let measure: ((Double, Bool) -> Void)?
    /// How many sentences there were at last, or nil at the start.
    @State
    private var count: Int?
    @Environment(\.textScale)
    private var scale

    var body: some View {
        let openPlace = page.openPlace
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
                .modifier(Arriving(after: delay(of: place)))
                .id(SentencePlace(number: place))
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
        .onChange(of: page.sentences.count, initial: true) { count = $1 }
    }

    /// Returns how long a sentence waits before it comes, or nil when it is there with the others.
    private func delay(of place: Int) -> Double? {
        // A sentence that a choice has brought comes at once.
        if let count, place >= count { return 0 }
        guard page.introduction != nil else { return nil }
        return SettingsDesign.FirstStart.delay + SettingsDesign.FirstStart.step * Double(place)
    }
}
