import HoursScreen
import SwiftUI

/// Draws the line around the weeks of a month or a year, which hangs from the top of the strip.
struct FramePainter {
    private let box: CGRect
    private let radius: Double
    private let width: Double

    /// Creates the painter of a frame, or nil for another form.
    init?(_ form: Mark.Form) {
        guard case .frame(let box, _, _) = form, case .frame(_, let radius, _) = form,
            case .frame(_, _, let width) = form
        else { return nil }
        self.box = CGRect(box)
        self.radius = radius
        self.width = width
    }

    /// Draws the line, which has no part at the upper edge of its box.
    func paint(_ color: Color, in context: GraphicsContext) {
        let feet = [CGPoint(x: box.minX, y: box.maxY), CGPoint(x: box.maxX, y: box.maxY)]
        let end = CGPoint(x: box.maxX, y: box.minY)
        let path = Path { path in
            path.move(to: box.origin)
            path.addArc(tangent1End: feet[0], tangent2End: feet[1], radius: radius)
            path.addArc(tangent1End: feet[1], tangent2End: end, radius: radius)
            path.addLine(to: end)
        }
        context.stroke(path, with: .color(color), lineWidth: width)
    }
}
