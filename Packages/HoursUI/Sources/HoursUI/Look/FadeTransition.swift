import SwiftUI

/// Lets something fade in and out, and takes no touch away from what lies below it while it does.
struct FadeTransition: Transition {
    func body(content: Content, phase: TransitionPhase) -> some View {
        content
            .opacity(phase.isIdentity ? 1 : 0)
            .allowsHitTesting(phase.isIdentity)
    }
}
