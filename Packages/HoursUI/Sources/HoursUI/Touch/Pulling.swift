import HoursScreen
import SwiftUI

/// Lets a finger pull at everything in a view, also where a button lies under it.
///
/// Once it pulls, no button hears of the same finger any more.
struct Pulling: ViewModifier {
    /// Takes a part of the movement.
    let report: (Drag) -> Void
    @State
    private var isPulled = false

    func body(content: Content) -> some View {
        content
            .disabled(isPulled)
            .gesture(
                PullGesture { drag in
                    isPulled = drag.isHeld
                    report(drag)
                }
            )
    }
}
