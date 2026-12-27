import HoursScreen
import SwiftUI

/// The block of a day on the line of a week: filled, or as an outline.
struct DayBlock: View {
    /// Where the block lies.
    let box: CGRect
    /// How round its corners are.
    let corner: Double
    /// Whether only the outline is drawn.
    let isOutline: Bool
    /// The colour.
    let color: Color
    /// The pixels of the screen.
    let grid: PixelGrid

    private var line: Double { grid.width(LineWidth.plain) }

    var body: some View {
        let form = RoundedRectangle(
            cornerRadius: min(corner, Double(box.width).half),
            style: .circular,
        )
        // A day of a few minutes has no room for an inner edge, so it is filled.
        if isOutline, box.width > line + line {
            form.strokeBorder(color, lineWidth: line)
        } else {
            form.fill(color)
        }
    }
}
