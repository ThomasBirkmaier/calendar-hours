import HoursScreen
import SwiftUI

/// The titles that can stand for a commute or for a sick day.
struct TitlesView: View {
    /// The titles.
    let page: TitlesPage
    /// Does what a tap asks for.
    let take: (Tap) -> Void

    var body: some View {
        let choices = page.choices.content ?? []
        VStack(alignment: .leading, spacing: 0) {
            if let explanation = page.explanation { QuestionNote(text: explanation) }
            ForEach(choices) { choice in
                if choice.id != choices.first?.id { ListLine() }
                ChoiceButton(
                    spoken: choice.spoken,
                    isChosen: choice.state == .chosen,
                    change: choice.change,
                    take: take,
                ) {
                    ChoiceRow(
                        name: choice.title,
                        account: nil,
                        week: [],
                        evidence: choice.state.words(choice.evidence),
                        widest: "",
                        isChosen: choice.state == .chosen,
                    ) {
                        EmptyView()
                    }
                }
            }
            if let note = page.note { QuestionNote(text: note) }
        }
    }
}
