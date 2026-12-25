import HoursScreen
import SwiftUI

/// The place of a question below its sentence, which has no height while the question is closed.
///
/// The question unfolds there while its choices fade in, and folds up again.
struct QuestionSlot: View {
    private typealias Design = SettingsDesign.Question

    /// The choices, or nil while the question is closed.
    let question: QuestionPage?
    /// How the device writes numbers.
    let formats: Formats
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    /// Is told how high the question is when it opens and whenever that changes, or nil.
    let measure: ((Double) -> Void)?
    /// What the question was when it closed, which still folds up.
    @State
    private var last: QuestionPage?
    @State
    private var height: Double?
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion

    var body: some View {
        let isOpen = question != nil
        Unfolded(part: isOpen ? 1 : 0) {
            if let shown = question ?? last {
                QuestionView(question: shown, formats: formats, take: take)
                    .onGeometryChange(for: Double.self) { area in
                        area.size.height
                    } action: { new in
                        height = new
                    }
                    .padding(.horizontal, Design.reach)
                    .opacity(isOpen ? 1 : 0)
                    .animation(.easeOut(duration: Design.comes), value: isOpen)
            }
        }
        .clipped()
        .padding(.horizontal, -Design.reach)
        .animation(reducesMotion ? nil : .easeOut(duration: Design.unfolds), value: isOpen)
        .allowsHitTesting(isOpen)
        .accessibilityHidden(!isOpen)
        .onChange(of: question, initial: true) { last = $1 ?? last }
        .onChange(of: isOpen ? height : nil) { if let new = $1 { measure?(new) } }
    }
}
