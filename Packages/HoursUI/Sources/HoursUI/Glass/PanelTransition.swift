import SwiftUI

/// Lets the panel of the rules grow out of its button and go back into it.
struct PanelTransition: Transition {
    func body(content: Content, phase: TransitionPhase) -> some View {
        content.modifier(PanelForm(isShown: phase.isIdentity))
    }
}
