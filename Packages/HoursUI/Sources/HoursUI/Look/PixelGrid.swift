import CoreGraphics

/// The pixels of a screen, between which straight edges lie so that they are sharp.
struct PixelGrid: Equatable {
    /// How many of them lie side by side in one point.
    let density: Double

    /// Returns the edge between two pixels that lies nearest to a place.
    func edge(near place: Double) -> Double {
        (place * density).rounded() / density
    }

    /// Returns the width of a line in whole pixels, which is at least one.
    func width(_ width: Double) -> Double {
        max((width * density).rounded(), 1) / density
    }

    /// Returns the first edge of a line around a place, so that both edges lie between two pixels.
    func edge(around middle: Double, width: Double) -> Double {
        edge(near: middle - self.width(width).half)
    }

    /// Returns a level line around a height.
    func level(_ middle: Double, from left: Double, to right: Double, width: Double) -> CGRect {
        CGRect(
            x: left,
            y: edge(around: middle, width: width),
            width: max(right - left, 0),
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
