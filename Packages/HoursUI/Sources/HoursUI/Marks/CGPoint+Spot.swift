import CoreGraphics
import HoursScreen

extension CGPoint {
    /// Creates the point of a picture.
    init(_ spot: Spot) {
        self.init(x: spot.left, y: spot.top)
    }
}
