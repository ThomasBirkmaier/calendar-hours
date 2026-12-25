import SwiftUI

/// How the way back to today comes and goes: it rises a little and grows to its size.
struct TodayTransition: Transition {
    private typealias Design = GlassDesign.Today

    /// Whether it only fades, because the person wants less motion.
    let isStill: Bool

    func body(content: Content, phase: TransitionPhase) -> some View {
        content
            .scaleEffect(phase.isIdentity || isStill ? 1 : Design.small)
            .offset(y: phase.isIdentity || isStill ? 0 : Design.lower)
            .opacity(phase.isIdentity ? 1 : 0)
    }
}
