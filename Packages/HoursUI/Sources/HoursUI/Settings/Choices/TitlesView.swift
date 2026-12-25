import HoursScreen
import SwiftUI

/// The titles that can stand for a commute or for a sick day.
struct TitlesView: View {
    /// The titles.
    let page: TitlesPage
    /// What a choice does, or nil when nothing stands above the titles.
    let explanation: String?
    /// Does what a tap asks for.
    let take: (Tap) -> Void

    var body: some View {
        let choices = page.choices.content ?? []
        VStack(alignment: .leading, spacing: 0) {
            if let explanation {
                QuestionNote(text: explanation, isRow: false)
            }
            if let note = page.note { QuestionNote(text: note, isRow: true) }
            ForEach(choices) { choice in
                if choice.id != choices.first?.id || page.note != nil { ListLine() }
                ChoiceButton(
                    spoken: choice.spoken,
                    isChosen: choice.state == .chosen,
                    change: choice.change,
                    take: take,
                ) {
                    ChoiceRow(
                        name: choice.title,
                        mark: choice.state.mark,
                        week: [],
                        evidence: choice.evidence?.text ?? "",
                        widest: "",
                        isChosen: choice.state == .chosen,
                    ) {
                        EmptyView()
                    }
                }
            }
        }
    }
}
