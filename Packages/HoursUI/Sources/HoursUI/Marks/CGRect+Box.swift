import CoreGraphics
import HoursScreen

extension CGRect {
    /// Creates the rectangle of a picture.
    init(_ box: Box) {
        self.init(x: box.left, y: box.top, width: box.width, height: box.height)
    }
}
