import HoursScreen
import SwiftUI

/// The titles that can stand for a sick day.
struct TitlesView: View {
    /// The titles.
    let page: TitlesPage
    /// Does what a tap asks for.
    let take: (Tap) -> Void

    var body: some View {
        let choices = page.choices.content ?? []
        VStack(alignment: .leading, spacing: 0) {
            if let note = page.note { QuestionNote(text: note, isRow: true) }
            ForEach(choices) { choice in
                if choice.id != choices.first?.id || page.note != nil { ListLine() }
                ChoiceButton(
                    spoken: choice.spoken,
                    isChosen: choice.isChosen,
                    change: choice.change,
                    take: take,
                ) {
                    ChoiceRow(
                        name: choice.title,
                        mark: nil,
                        week: [],
                        evidence: choice.evidence?.text ?? "",
                        widest: "",
                        state: choice.isChosen ? .chosen : .open,
                    ) {
                        EmptyView()
                    }
                }
            }
        }
    }
}
