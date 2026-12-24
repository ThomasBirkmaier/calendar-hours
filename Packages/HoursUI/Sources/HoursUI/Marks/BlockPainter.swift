import HoursScreen
import SwiftUI

/// Draws a day or an event as a rounded rectangle, filled or as an outline.
struct BlockPainter {
    /// The part of an outline that lies outside of its middle.
    private static let outside = 0.5

    /// The block.
    let block: Mark.Block

    private var space: CGRect { CGRect(block.box) }
    /// The rectangle with the round corners of the block.
    private var shape: UnevenRoundedRectangle {
        UnevenRoundedRectangle(
            topLeadingRadius: block.corners.upper,
            bottomLeadingRadius: block.corners.lower,
            bottomTrailingRadius: block.corners.lower,
            topTrailingRadius: block.corners.upper,
            style: .circular,
        )
    }

    /// Draws the block.
    ///
    /// An outline lies inside of the block, so both kinds have the same size. A block that is too
    /// small for an outline is filled, as nothing of its inside could be seen.
    func paint(_ color: Color, in context: GraphicsContext) {
        guard block.box.width > 0, block.box.height > 0 else { return }
        if let outline = block.outline, min(space.width, space.height) > outline + outline {
            let line = shape.inset(by: outline * Self.outside).path(in: space)
            context.stroke(line, with: .color(color), lineWidth: outline)
        } else {
            context.fill(shape.path(in: space), with: .color(color))
        }
    }
}
