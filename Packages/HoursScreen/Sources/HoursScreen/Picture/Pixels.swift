/// The pixels of a screen, between which straight edges lie so that they are sharp.
struct Pixels: Hashable, Sendable {
    /// How many of them lie side by side in one point.
    let density: Double

    /// Returns the edge between two pixels that lies nearest to a place.
    func edge(near place: Double) -> Double { (place * density).rounded() / density }

    /// Returns the width of a line in whole pixels, which is at least one.
    func width(_ width: Double) -> Double { max((width * density).rounded(), 1) / density }

    /// Returns the middle of a line so that both of its sides lie between two pixels.
    func middle(near place: Double, width: Double) -> Double {
        let half = self.width(width).half
        return edge(near: place - half) + half
    }

    /// Returns the box with all of its edges between two pixels.
    ///
    /// Each edge finds its place by itself, so boxes that touch still touch. None vanishes.
    func box(_ box: Box) -> Box {
        let (left, top) = (edge(near: box.left), edge(near: box.top))
        return Box(
            left: left,
            top: top,
            width: max(edge(near: box.right) - left, width(0)),
            height: max(edge(near: box.bottom) - top, width(0)),
        )
    }
}
