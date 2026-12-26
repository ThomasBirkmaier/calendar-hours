import HoursScreen
import SwiftUI

/// Tells what lies below the pointer of a window, as long as this is the one in front.
///
/// It asks again when the view below a resting pointer changes.
struct Hovering<Reading: Equatable>: ViewModifier {
    /// Returns what lies at a spot of the view, or nil when nothing does.
    let read: (Spot) -> Reading?
    /// Takes what lies below the pointer from now on.
    let tell: (Reading?) -> Void
    @Environment(\.isInFront)
    private var isInFront
    /// Where the pointer is, or nil beside the view.
    @State
    private var spot: Spot?

    func body(content: Content) -> some View {
        content
            .onContinuousHover { phase in
                spot =
                    switch phase {
                    case .active(let place): Spot(left: place.x, top: place.y)
                    case .ended: nil
                    }
            }
            .onChange(of: isInFront ? spot.flatMap(read) : nil) { tell($1) }
            .onDisappear { tell(nil) }
    }
}
