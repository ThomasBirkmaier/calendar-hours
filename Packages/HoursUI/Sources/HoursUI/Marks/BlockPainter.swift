import HoursScreen
import SwiftUI

/// Draws a day or an event as a rounded rectangle, filled or as an outline.
struct BlockPainter {
    /// The part of an outline that lies outside of its middle.
    private static let outside = 0.5

    private let box: Box
    private let corners: Corners
    private let outline: Double?

    /// The rectangle with the round corners of the block.
    private var shape: UnevenRoundedRectangle {
        UnevenRoundedRectangle(
            topLeadingRadius: corners.upper,
            bottomLeadingRadius: corners.lower,
            bottomTrailingRadius: corners.lower,
            topTrailingRadius: corners.upper,
            style: .circular,
        )
    }

    /// Creates the painter of a block, or nil for another form.
    init?(_ form: Mark.Form) {
        guard case .block(let box, _, _) = form, case .block(_, let corners, _) = form,
            case .block(_, _, let outline) = form
        else { return nil }
        self.box = box
        self.corners = corners
        self.outline = outline
    }

    /// Draws the block.
    ///
    /// An outline lies inside of the block, so both kinds have the same size. A block that is too
    /// small for an outline is filled, as nothing of its inside could be seen.
    func paint(_ color: Color, in context: GraphicsContext) {
        guard box.width > 0, box.height > 0 else { return }
        if let outline, min(box.width, box.height) > outline + outline {
            let line = shape.inset(by: outline * Self.outside).path(in: CGRect(box))
            context.stroke(line, with: .color(color), lineWidth: outline)
        } else {
            context.fill(shape.path(in: CGRect(box)), with: .color(color))
        }
    }
}
