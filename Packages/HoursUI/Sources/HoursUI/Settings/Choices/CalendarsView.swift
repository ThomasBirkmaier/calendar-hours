import HoursScreen
import SwiftUI

/// The calendars that can have a role.
struct CalendarsView: View {
    /// The calendars.
    let page: CalendarsPage
    /// What a choice does, or nil when nothing stands above the calendars.
    let explanation: String?
    /// Does what a tap asks for.
    let take: (Tap) -> Void

    var body: some View {
        let choices = page.choices.content ?? []
        let evidence = choices.map { $0.evidence?.text ?? "" }
        let widest = evidence.max { $0.count < $1.count } ?? ""
        VStack(alignment: .leading, spacing: 0) {
            if let explanation { QuestionNote(text: explanation, isRow: false) }
            ForEach(Array(zip(choices, evidence)), id: \.0.id) { choice, evidence in
                if choice.id != choices.first?.id { ListLine() }
                ChoiceButton(
                    spoken: choice.spoken,
                    isChosen: choice.state == .chosen,
                    change: choice.change,
                    take: take,
                ) {
                    ChoiceRow(
                        name: choice.name,
                        mark: choice.account,
                        week: choice.week,
                        evidence: evidence,
                        widest: widest,
                        isChosen: choice.state == .chosen,
                    ) {
                        // “None” begins where the dots of the others stand.
                        if choice.id != .noCalendar { CalendarDot(calendar: choice.id) }
                    }
                }
            }
            if let note = page.note { QuestionNote(text: note, isRow: true) }
        }
    }
}
