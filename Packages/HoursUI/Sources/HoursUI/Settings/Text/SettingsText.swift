import HoursScreen
import SwiftUI

/// The text of the settings, which scrolls when it is longer than its area.
struct SettingsText: View {
    private typealias Design = SettingsDesign.Text

    /// What the settings say.
    let page: SettingsPage
    /// The area of the text and the height of its sentences.
    let geometry: SettingsGeometry
    /// The left and the right edge of the text.
    let sides: ClosedRange<Double>
    /// How the device writes numbers.
    let formats: Formats
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @State
    private var position = ScrollPosition(edge: .top)
    @State
    private var reach = ScrollReach()
    /// The least height of the text, which keeps the room of a question while it moves.
    ///
    /// Otherwise the text could not scroll to a question that has yet to unfold, and would jump
    /// when one folds up.
    @State
    private var least = 0.0
    /// How far the text has to scroll, or nil when it is there.
    @State
    private var goal: Double?
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion

    /// The height of the text without a question.
    private var plain: Double {
        geometry.top(of: page.sentences.count, isIntroduced: page.introduction != nil)
    }

    /// The height of a choice of the open question.
    private var row: Double {
        let isLow = if case .calendars = page.question { true } else { false }
        typealias Question = SettingsDesign.Question
        return (isLow ? Question.choice : Question.row) * geometry.text
    }

    var body: some View {
        ScrollView {
            SentencesView(
                page: page,
                line: geometry.line,
                formats: formats,
                take: take,
                measure: bringIntoView,
            )
            .padding(.leading, sides.lowerBound)
            .frame(width: sides.upperBound, alignment: .leading)
            .padding(.top, Design.head)
            .frame(
                maxWidth: .infinity,
                minHeight: max(geometry.area, least),
                alignment: .topLeading,
            )
            .background { closing }
        }
        .scrollPosition($position)
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .onScrollGeometryChange(for: ScrollReach.self, of: ScrollReach.init) { reach = $1 }
        .mask { ScrollFade(reach: reach) }
        .onChange(of: page.closing) { if $1 == nil { goBack() } }
        // The text has the new room only after the change that has given it.
        .task(id: goal) { if let goal { scroll(to: goal) } }
    }

    /// A tap beside the choices closes the question.
    @ViewBuilder
    private var closing: some View {
        if let tap = page.closing {
            Button {
                take(tap)
            } label: {
                Color.clear.contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityHidden(true)
        }
    }

    /// Scrolls to the open question once its height is known.
    private func bringIntoView(_ question: Double) {
        guard let place = page.openPlace else { return }
        least = plain + question
        goal = geometry.offset(
            top: geometry.top(of: place, isIntroduced: page.introduction != nil),
            question: question,
            row: row,
            now: reach.offset,
        )
    }

    /// Scrolls to where the text ends without the question, and only then gives up its room.
    private func goBack() {
        goal = min(reach.offset, max(plain - geometry.area, 0))
    }

    private func scroll(to offset: Double) {
        let change = Animation.easeInOut(duration: SettingsDesign.Question.scrolls)
        withAnimation(reducesMotion ? nil : change) {
            position.scrollTo(y: offset)
        } completion: {
            goal = nil
            if page.closing == nil { least = 0 }
        }
    }
}
