import HoursScreen
import SwiftUI

/// Draws the line around the weeks of a month or a year, which hangs from the top of the strip.
struct FramePainter {
    /// The frame.
    let frame: Mark.Frame

    /// Draws the line, which has no part at the upper edge of its box.
    func paint(_ color: Color, in context: GraphicsContext) {
        let box = CGRect(frame.box)
        let feet = [CGPoint(x: box.minX, y: box.maxY), CGPoint(x: box.maxX, y: box.maxY)]
        let end = CGPoint(x: box.maxX, y: box.minY)
        let path = Path { path in
            path.move(to: box.origin)
            path.addArc(tangent1End: feet[0], tangent2End: feet[1], radius: frame.radius)
            path.addArc(tangent1End: feet[1], tangent2End: end, radius: frame.radius)
            path.addLine(to: end)
        }
        context.stroke(path, with: .color(color), lineWidth: frame.width)
    }
}
