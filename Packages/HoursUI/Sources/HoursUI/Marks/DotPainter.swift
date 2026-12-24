import HoursScreen
import SwiftUI

/// Draws a dot.
struct DotPainter {
    private let middle: Spot
    private let radius: Double

    /// The square around it.
    var frame: CGRect {
        CGRect(origin: CGPoint(middle), size: .zero).insetBy(dx: -radius, dy: -radius)
    }

    /// Creates the painter of a dot, or nil for another form.
    init?(_ form: Mark.Form) {
        guard case .dot(let middle, _) = form, case .dot(_, let radius) = form else { return nil }
        self.middle = middle
        self.radius = radius
    }

    /// Draws the dot.
    func paint(_ color: Color, in context: GraphicsContext, through bend: RunnerBend?) {
        let dot = Path(ellipseIn: frame)
        context.fill(bend?.outline(of: dot) ?? dot, with: .color(color))
    }
}
