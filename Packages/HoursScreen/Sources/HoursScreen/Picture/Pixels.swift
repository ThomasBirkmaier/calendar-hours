/// The pixels of a screen, between which straight edges lie so that they are sharp.
struct Pixels: Hashable, Sendable {
    /// More than what a place can have lost in its last digits, in pixels.
    private static let noise = 0.000001

    /// How many of them lie side by side in one point.
    let density: Double
    /// The places at which upright edges lie between two of them.
    ///
    /// Everywhere else such an edge stays where it is.
    var sides = -Double.infinity...Double.infinity

    /// Returns the edge between two pixels that lies nearest to a place.
    ///
    /// For a place in the middle of a pixel it is always the right one. If the last digits of the
    /// place decided, things of the same width would differ by a pixel.
    func edge(near place: Double) -> Double {
        (place * density + Self.noise).rounded() / density
    }

    /// Returns the same for an upright edge.
    func side(near place: Double) -> Double {
        sides.contains(place) ? edge(near: place) : place
    }

    /// Returns the width of a line in whole pixels, which is at least one.
    func width(_ width: Double) -> Double { max((width * density).rounded(), 1) / density }

    /// Returns the middle of a line so that both of its sides lie between two pixels.
    func middle(near place: Double, width: Double) -> Double {
        let half = self.width(width).half
        return edge(near: place - half) + half
    }

    /// Returns the same for an upright line.
    func side(near place: Double, width: Double) -> Double {
        sides.contains(place) ? middle(near: place, width: width) : place
    }

    /// Returns the box with all of its edges between two pixels.
    ///
    /// Each edge finds its place by itself, so boxes that touch still touch. None vanishes.
    func box(_ box: Box) -> Box {
        let (left, top) = (side(near: box.left), edge(near: box.top))
        return Box(
            left: left,
            top: top,
            width: max(side(near: box.right) - left, width(0)),
            height: max(edge(near: box.bottom) - top, width(0)),
        )
    }
}
