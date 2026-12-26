import SwiftUI

/// Lets a row of a list fall into its place when it comes.
struct Falling: Transition {
    /// How far a row falls, in points.
    static let way = 8.0

    /// How far this one does, which is nothing for who wants less motion.
    let depth: Double

    func body(content: Content, phase: TransitionPhase) -> some View {
        content
            .opacity(phase.isIdentity ? 1 : 0)
            .offset(y: phase.isIdentity ? 0 : -depth)
    }
}
