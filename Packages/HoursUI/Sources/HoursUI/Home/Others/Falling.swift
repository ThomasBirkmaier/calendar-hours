import SwiftUI

/// Lets a row of the list of all calendars fall into its place when it comes.
///
/// It fades where it stands when it goes.
struct Falling: Transition {
    /// How far a row falls, in points.
    static let way = 8.0

    func body(content: Content, phase: TransitionPhase) -> some View {
        content
            .opacity(phase.isIdentity ? 1 : 0)
            .offset(y: phase == .willAppear ? -Self.way : 0)
    }
}
