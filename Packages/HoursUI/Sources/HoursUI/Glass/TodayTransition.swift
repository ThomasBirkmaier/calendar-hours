import SwiftUI

/// How the way back to today comes and goes: it rises a little and grows to its size.
struct TodayTransition: Transition {
    private typealias Design = GlassDesign.Today

    func body(content: Content, phase: TransitionPhase) -> some View {
        content
            .scaleEffect(phase.isIdentity ? 1 : Design.small)
            .offset(y: phase.isIdentity ? 0 : Design.lower)
            .opacity(phase.isIdentity ? 1 : 0)
    }
}
