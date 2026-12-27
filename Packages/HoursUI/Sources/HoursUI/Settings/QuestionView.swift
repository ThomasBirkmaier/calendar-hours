import HoursScreen
import SwiftUI

/// The choices behind a word of the settings.
struct QuestionView: View {
    /// The choices.
    let question: QuestionPage
    /// What stands above the calendars, also after one has been ticked, or nil.
    let explanation: String?
    /// How the device writes numbers.
    let formats: Formats
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(\.settingsSizes)
    private var sizes
    @Environment(\.textScale)
    private var scale
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion

    var body: some View {
        Group {
            switch question {
            case .calendars(let page):
                CalendarsView(page: page, explanation: explanation, take: take)
            case .titles(let page):
                if page.all == nil {
                    TitlesView(page: page, take: take)
                } else {
                    HolidaysView(page: page, take: take)
                }
            case .targets(let page): TargetsView(page: page, formats: formats, take: take)
            case .goal(let page): GoalView(page: page, formats: formats, take: take)
            }
        }
        // Rows that come and go fade, and the others move.
        .animation(
            reducesMotion ? nil : .easeOut(duration: SettingsDesign.Question.unfolds),
            value: QuestionRows(question, explanation: explanation, scale: scale, sizes),
        )
        // The box of a button takes all the height that it is offered.
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, SettingsDesign.Question.head)
        .padding(.bottom, SettingsDesign.Question.foot)
        // A tap that misses a button by a little does nothing, instead of closing the question.
        .background { Color.clear.contentShape(.rect) }
        .accessibilityElement(children: .contain)
    }
}
