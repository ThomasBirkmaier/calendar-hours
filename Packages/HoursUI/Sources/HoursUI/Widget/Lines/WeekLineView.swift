import HoursScreen
import SwiftUI

/// The line of a week: its days one after the other, and the target behind them.
///
/// It takes the whole widget, in which it knows its place.
struct WeekLineView: View {
    /// Between the last day and the rail.
    private static let gap = 3.0
    /// The notches begin this far outside the days.
    private static let start = 2.5
    private static let notch = 3.0

    /// The days and the target.
    let line: WeekLine
    /// Where the days lie in the widget, all the way to the end of the scale.
    let box: CGRect
    /// Whether each day has its letter.
    let hasLetters: Bool
    /// The pixels of the screen.
    let grid: PixelGrid
    @Environment(\.palette)
    private var palette

    private var filled: [WeekLine.Block] { line.blocks.filter(\.isFilled) }
    private var outlined: [WeekLine.Block] { line.blocks.filter { !$0.isFilled } }

    var body: some View {
        ZStack {
            Board {
                DayBlocks(blocks: filled, isOutline: false, grid: grid)
                    .fill(palette.color(of: .site))
                    .fills(box)
                // What lies behind the widget shows through the letters.
                letters(of: filled).blendMode(.destinationOut)
            }
            .compositingGroup()
            Board {
                DayBlocks(blocks: outlined, isOutline: true, grid: grid)
                    .fill(palette.color(of: .home), style: FillStyle(eoFill: true))
                    .fills(box)
                letters(of: outlined).foregroundStyle(palette.color(of: .ink))
                target
            }
        }
    }

    @ViewBuilder
    private var target: some View {
        if let place = line.target {
            Rectangle().fill(palette.color(of: .rail)).fills(rail(to: box.minX + box.width * place))
            Notches(
                place: place,
                start: Double(box.height).half + Self.start,
                length: Self.notch,
                grid: grid,
            )
            .fill(palette.color(of: .ink))
            .fills(box)
        }
    }

    /// Returns the line from behind the last day to the target.
    private func rail(to end: Double) -> CGRect {
        let isEmpty = line.blocks.isEmpty
        let first = box.minX + (isEmpty ? 0 : box.width * line.filled + Self.gap)
        return grid.level(box.midY, from: first, to: end, width: LineWidth.fine)
    }

    @ViewBuilder
    private func letters(of blocks: [WeekLine.Block]) -> some View {
        if hasLetters {
            ForEach(blocks) { block in
                let day = block.box(on: box, grid)
                if day.width >= DayLetter.room { DayLetter(block: block, box: day) }
            }
        }
    }
}
