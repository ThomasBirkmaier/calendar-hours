import CoreGraphics
import HoursScreen

extension CGPoint {
    /// Creates the point of a picture.
    init(_ spot: Spot) {
        self.init(x: spot.left, y: spot.top)
    }
}

extension Spot {
    /// Creates the spot of a point.
    init(_ point: CGPoint) {
        self.init(left: point.x, top: point.y)
    }
}
