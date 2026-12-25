import CoreGraphics
import HoursScreen

extension HomeMeasures {
    /// From the edge of the window to the box of a figure for a finger, and to its frame.
    static let side = 8.0

    /// Everything above the strip.
    var whole: CGRect { CGRect(x: 0, y: 0, width: width, height: heights.strip) }

    /// Returns the box between four edges.
    func box(from left: Double, to right: Double, top: Double, foot: Double) -> CGRect {
        CGRect(x: left, y: top, width: max(right - left, 0), height: max(foot - top, 0))
    }
}
