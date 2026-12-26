import SwiftUI

/// Moves rows to a new place little by little, although their scroll view is there at once.
///
/// So the spring that moves the rows among themselves is the only one on the way, and a finger can
/// take hold of the list at any time.
struct CatchingUp: GeometryEffect {
    /// How far the scroll view has gone on its own, all ways together, in points.
    let way: Double
    /// How much of it the rows have made up for, and how many ways they have gone.
    ///
    /// The number is there for a way on which the scroll view stays where it is. It makes this way
    /// take as long as the rows need among themselves.
    private var made: AnimatablePair<Double, Double>

    var animatableData: AnimatablePair<Double, Double> {
        get { made }
        set { made = newValue }
    }

    /// Creates the effect for rows that have made up for all ways.
    init(way: Double, number: Int) {
        self.way = way
        made = AnimatablePair(way, Double(number))
    }

    func effectValue(size _: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX: 0, y: way - made.first))
    }
}
