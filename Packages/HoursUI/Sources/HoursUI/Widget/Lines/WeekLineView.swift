import HoursScreen
import SwiftUI

/// The line of a week: its days one after the other, and the target behind them.
///
/// It takes the whole widget, in which it knows its place.
struct WeekLineView: View {
    /// Between the last day and the rail.
    private static let gap = 3.0

    /// The days and the target.
    let line: WeekLine
    /// Where the days lie in the widget, all the way to the end of the scale.
    let box: CGRect
    /// The measures and the tones.
    let look: WeekLook
    /// The pixels of the screen.
    let grid: PixelGrid
    @Environment(\.palette)
    private var palette

    var body: some View {
        Board {
            ForEach(line.blocks) { block in
                let day = block.box(on: box, air: look.air, grid)
                WidgetDay(block: block, size: day.size, look: look, grid: grid).fills(day)
            }
            target
        }
    }

    @ViewBuilder
    private var target: some View {
        if let place = line.target {
            Rectangle().fill(palette.color(of: .rail)).fills(rail(to: box.minX + box.width * place))
            Notches(
                place: place,
                start: Double(box.height).half + look.start,
                length: look.notch,
                grid: grid,
            )
            .fill(palette.color(of: look.target))
            .fills(box)
        }
    }

    /// Returns the line from behind the last day to the target.
    private func rail(to end: Double) -> CGRect {
        let isEmpty = line.blocks.isEmpty
        let first = box.minX + (isEmpty ? 0 : box.width * line.filled + Self.gap)
        return grid.level(box.midY, from: first, to: end, width: LineWidth.fine)
    }
}
