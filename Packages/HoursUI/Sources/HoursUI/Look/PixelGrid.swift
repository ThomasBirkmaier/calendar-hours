import CoreGraphics

/// The pixels of a screen, between which straight edges lie so that they are sharp.
///
/// It rounds as `Pixels` does in the package of the screen, which does not hand it out.
struct PixelGrid: Equatable {
    /// More than what a place can have lost in its last digits, in pixels.
    private static let noise = 0.000001

    /// How many of them lie side by side in one point.
    let density: Double

    /// Returns the edge between two pixels that lies nearest to a place, or the right one of two.
    func edge(near place: Double) -> Double {
        (place * density + Self.noise).rounded() / density
    }

    /// Returns the width of a line in whole pixels, which is at least one.
    func width(_ width: Double) -> Double {
        max((width * density).rounded(), 1) / density
    }

    /// Returns the first edge of a line around a place, so that both edges lie between two pixels.
    func edge(around middle: Double, width: Double) -> Double {
        edge(near: middle - self.width(width).half)
    }

    /// Returns the outer edge of a line that lies around a box, with its middle on the edges of it.
    func frame(around box: CGRect, width: Double) -> CGRect {
        let (left, top) = (
            edge(around: box.minX, width: width), edge(around: box.minY, width: width),
        )
        return CGRect(
            x: left,
            y: top,
            width: edge(around: box.maxX, width: width) + self.width(width) - left,
            height: edge(around: box.maxY, width: width) + self.width(width) - top,
        )
    }

    /// Returns a level line around a height.
    func level(_ middle: Double, from left: Double, to right: Double, width: Double) -> CGRect {
        CGRect(
            x: edge(near: left),
            y: edge(around: middle, width: width),
            width: max(edge(near: right) - edge(near: left), 0),
            height: self.width(width),
        )
    }

    /// Returns an upright line around a place.
    func upright(_ middle: Double, from top: Double, to foot: Double, width: Double) -> CGRect {
        CGRect(
            x: edge(around: middle, width: width),
            y: edge(near: top),
            width: self.width(width),
            height: max(edge(near: foot) - edge(near: top), 0),
        )
    }
}
