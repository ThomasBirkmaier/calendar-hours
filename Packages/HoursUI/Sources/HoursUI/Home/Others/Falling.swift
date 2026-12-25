import SwiftUI

/// Lets a row of the list of all calendars fall into its place when it comes.
///
/// It only leaves once nothing is seen of it any more.
struct Falling: Transition {
    /// How far a row falls, in points.
    static let way = 8.0

    func body(content: Content, phase: TransitionPhase) -> some View {
        let isComing = phase == .willAppear
        content
            .opacity(isComing ? 0 : 1)
            .offset(y: isComing ? -Self.way : 0)
    }
}
