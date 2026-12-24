import HoursScreen
import SwiftUI

/// Draws a line between two points.
struct LinePainter {
    private let start: Spot
    private let end: Spot
    private let width: Double

    /// An area that has room for it at any angle.
    var frame: CGRect {
        CGRect(origin: CGPoint(start), size: .zero)
            .union(CGRect(origin: CGPoint(end), size: .zero))
            .insetBy(dx: -width, dy: -width)
    }

    /// Creates the painter of a line, or nil for another form.
    init?(_ form: Mark.Form) {
        guard case .line(let start, _, _) = form, case .line(_, let end, _) = form,
            case .line(_, _, let width) = form
        else { return nil }
        self.start = start
        self.end = end
        self.width = width
    }

    /// Draws the line.
    func paint(_ color: Color, in context: GraphicsContext, through bend: RunnerBend?) {
        let path = Path { path in
            path.move(to: CGPoint(start))
            path.addLine(to: CGPoint(end))
        }
        context.stroke(bend?.outline(of: path) ?? path, with: .color(color), lineWidth: width)
    }
}
