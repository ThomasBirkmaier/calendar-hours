import SwiftUI

/// Tells a panel of glass and what stands on it whether the panel is there, or comes or goes.
struct PanelTransition: Transition {
    func body(content: Content, phase: TransitionPhase) -> some View {
        content.environment(\.isShown, phase.isIdentity)
    }
}
