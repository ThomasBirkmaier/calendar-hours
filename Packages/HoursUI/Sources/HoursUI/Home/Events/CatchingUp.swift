import SwiftUI

/// Moves rows to a new place little by little, although their scroll view is there at once.
///
/// So the spring that moves the rows among themselves is the only one on the way, and a finger can
/// take hold of the list at any time.
struct CatchingUp: GeometryEffect {
    /// How far the scroll view has gone on its own, all ways together, in points.
    let way: Double
    /// How much of it the rows have made up for.
    private var made: Double

    var animatableData: Double {
        get { made }
        set { made = newValue }
    }

    init(way: Double) {
        self.way = way
        made = way
    }

    func effectValue(size _: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX: 0, y: way - made))
    }
}
