import HoursScreen
import SwiftUI

/// Draws a dot.
struct DotPainter {
    private let middle: Spot
    private let radius: Double

    /// Creates the painter of a dot, or nil for another form.
    init?(_ form: Mark.Form) {
        guard case .dot(let middle, _) = form, case .dot(_, let radius) = form else { return nil }
        self.middle = middle
        self.radius = radius
    }

    /// Draws the dot.
    func paint(_ color: Color, in context: GraphicsContext) {
        let frame = CGRect(origin: CGPoint(middle), size: .zero).insetBy(dx: -radius, dy: -radius)
        context.fill(Path(ellipseIn: frame), with: .color(color))
    }
}
