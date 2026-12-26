import HoursScreen
import SwiftUI

/// The text of the settings, which scrolls when it is longer than its area.
struct SettingsText: View {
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
    private var watch = ScrollWatch()
    /// The height of the open question, or nil until it is known and while none is open.
    @State
    private var question: Double?
    /// The height of the text as it stands now, or nil until it is known and where nobody asks.
    @State
    private var height: Double?
    /// The least height of the text, which keeps the room of a question while it moves.
    ///
    /// Otherwise the text could not scroll to a question that has yet to unfold, and would jump
    /// when one folds up.
    @State
    private var least = 0.0
    /// Where the text has to scroll, or nil when it is there.
    @State
    private var goal: ScrollGoal?
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion

    /// The height of the text without a question.
    private var plain: Double {
        geometry.height(of: page.sentences.count, isIntroduced: page.introduction != nil)
    }

    var body: some View {
        ScrollView {
            SentencesView(
                page: page,
                line: geometry.line,
                formats: formats,
                take: take,
                measure: measure,
            )
            .onGeometryChange(for: Double?.self) { area in
                geometry.fitsText ? area.size.height : nil
            } action: { new in
                height = new
            }
            .padding(.leading, sides.lowerBound)
            .frame(width: sides.upperBound, alignment: .leading)
            .frame(
                maxWidth: .infinity,
                minHeight: max(geometry.least, least),
                alignment: .topLeading,
            )
            .background { ClosingButton(page: page, take: take) }
        }
        .scrollPosition($position)
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .onScrollGeometryChange(for: ScrollReach.self, of: ScrollReach.init) { _, new in
            watch.reach = new
        }
        .mask { ScrollFade(watch: watch) }
        .frame(height: geometry.height(for: height ?? plain))
        .onChange(of: page.openPlace) { if $1 == nil { goBack() } }
        .onChange(of: geometry) { if let question { keepInView(question) } }
        // The text has the new room only after the change that has given it.
        .task(id: goal) { if let goal { scroll(to: goal) } }
    }

    /// Takes over the height of the open question.
    private func measure(_ height: Double, isNew: Bool) {
        question = height
        if isNew || goal != nil { bringIntoView(height) } else { keepInView(height) }
    }

    /// Scrolls to a question that has just been opened.
    private func bringIntoView(_ height: Double) {
        guard let place = page.openPlace, let open = page.question else { return }
        least = geometry.room(for: plain + height)
        let offset = geometry.offset(
            top: geometry.top(of: place, isIntroduced: page.introduction != nil),
            question: height,
            rows: QuestionRows(
                open,
                explanation: open.explanation,
                scale: geometry.text,
                geometry.sizes,
            ),
            now: watch.reach.offset,
        )
        goal = ScrollGoal(offset: offset, room: least)
    }

    /// Leaves the text where it is when the open question has got higher or lower.
    ///
    /// Otherwise the choices would run away from under the finger.
    private func keepInView(_ height: Double) {
        let highest = max(plain + height - geometry.area, 0)
        let room = geometry.room(for: plain + height)
        if watch.reach.offset > highest {
            goal = ScrollGoal(offset: highest, room: room)
        } else {
            least = room
        }
    }

    /// Scrolls to where the text ends without the question, and only then gives up its room.
    private func goBack() {
        question = nil
        let highest = max(plain - geometry.area, 0)
        goal = ScrollGoal(offset: min(watch.reach.offset, highest), room: 0)
    }

    private func scroll(to reached: ScrollGoal) {
        let change = Animation.easeInOut(duration: SettingsDesign.Question.scrolls)
        withAnimation(reducesMotion ? nil : change) {
            position.scrollTo(y: reached.offset)
        } completion: {
            // Meanwhile, another question can have been opened.
            guard goal == reached else { return }
            goal = nil
            least = reached.room
        }
    }
}
