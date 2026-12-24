import HoursScreen
import SwiftUI

/// A hairline across the window with short ticks below it.
struct EmptyScale: View {
    private typealias Design = AccessDesign.Week

    /// The pixels of the screen.
    let grid: PixelGrid
    @Environment(\.palette)
    private var palette

    var body: some View {
        Canvas { context, size in
            var ticks = Path()
            for left in stride(from: 0, through: size.width, by: Design.step) {
                ticks.addRect(grid.upright(left, from: 0, to: Design.tick, width: LineWidth.hair))
            }
            context.fill(ticks, with: .color(palette.color(of: .edge)))
            let line = CGRect(x: 0, y: 0, width: size.width, height: grid.width(LineWidth.hair))
            context.fill(Path(line), with: .color(palette.color(of: .line)))
        }
        .frame(height: Design.tick)
    }
}
