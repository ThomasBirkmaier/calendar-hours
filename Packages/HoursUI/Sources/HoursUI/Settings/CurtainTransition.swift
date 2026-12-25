import SwiftUI

/// Lets the text of the settings fade where it stands when they close.
///
/// It comes with the figures, which uncover it.
struct CurtainTransition: Transition {
    /// Whether it fades in as well, because the figures do not move.
    let fadesIn: Bool

    func body(content: Content, phase: TransitionPhase) -> some View {
        content.opacity(phase == .didDisappear || (fadesIn && phase == .willAppear) ? 0 : 1)
    }
}
