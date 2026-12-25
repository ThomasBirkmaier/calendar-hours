import HoursScreen
import SwiftUI

/// The place of a question below its sentence, which has no height while the question is closed.
///
/// The question unfolds there while its choices fade in, and folds up again. When its rows come or
/// go meanwhile, what stands below it moves along.
struct QuestionSlot: View {
    private typealias Design = SettingsDesign.Question

    /// The choices, or nil while the question is closed.
    let question: QuestionPage?
    /// How the device writes numbers.
    let formats: Formats
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    /// Is told how high the question is and whether it has just been opened, or nil.
    let measure: ((Double, Bool) -> Void)?
    /// What the question was when it closed, which still folds up.
    @State
    private var last: QuestionPage?
    @State
    private var height: Double?
    @State
    private var explanation = KeptExplanation()
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion

    private var change: Animation? {
        reducesMotion ? nil : .easeOut(duration: Design.unfolds)
    }

    var body: some View {
        let isOpen = question != nil
        Unfolded(part: isOpen ? 1 : 0, height: height) {
            if let shown = question ?? last {
                QuestionView(
                    question: shown,
                    explanation: explanation.text(of: shown),
                    formats: formats,
                    take: take,
                )
                .onGeometryChange(for: Double.self) { area in
                    area.size.height
                } action: { new in
                    // The first height is that of the question and no way from another one.
                    withAnimation(height == nil ? nil : change) { height = new }
                }
                .padding(.horizontal, Design.reach)
                .opacity(isOpen ? 1 : 0)
                .animation(.easeOut(duration: Design.comes), value: isOpen)
                // Only the fade takes this time, not the way that the choices move meanwhile.
                .geometryGroup()
            }
        }
        .clipped()
        .padding(.horizontal, -Design.reach)
        .animation(change, value: isOpen)
        .disabled(!isOpen)
        .accessibilityHidden(!isOpen)
        .onChange(of: question, initial: true) { old, new in
            last = new ?? last
            if old == nil { explanation = KeptExplanation() }
            explanation.keep(new)
        }
        .onChange(of: isOpen ? height : nil) { old, new in
            if let new { measure?(new, old == nil) }
        }
        .task(id: isOpen) { if !isOpen { await leave() } }
    }

    /// Gives up the choices once they have folded up.
    private func leave() async {
        guard (try? await Task.sleep(for: .seconds(Design.unfolds))) != nil else { return }
        (last, height, explanation) = (nil, nil, KeptExplanation())
    }
}
