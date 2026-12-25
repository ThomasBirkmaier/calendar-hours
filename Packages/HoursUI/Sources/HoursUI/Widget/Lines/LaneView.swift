import HoursScreen
import SwiftUI

/// A bar with its rail, its target and the mark of today.
struct LaneView: View {
    private static let mark = 11.0
    /// The bar is open on both sides of the mark of today.
    private static let gap = 1.333

    /// What the bar shows.
    let lane: Lane
    /// Its measures.
    let look: LaneLook
    /// The tones of the bar and of its rail.
    let bar: Color
    let rail: Color
    /// The pixels of the screen.
    let grid: PixelGrid
    @Environment(\.palette)
    private var palette

    var body: some View {
        ZStack {
            open(Bar(part: lane.rail, thickness: LineWidth.fine, grid: grid)).fill(rail)
            open(Bar(part: lane.filled, thickness: look.thickness, grid: grid)).fill(bar)
            if let target = lane.target {
                Notches(place: target, start: look.start, length: look.notch, grid: grid)
                    .fill(palette.color(of: .ink))
            }
            if let today = lane.today {
                UprightMark(place: today, width: LineWidth.now, height: Self.mark, grid: grid)
                    .fill(palette.color(of: .now))
            }
        }
    }

    /// Returns a bar without what lies beside the mark of today.
    private func open(_ whole: Bar) -> OpenBar {
        guard let today = lane.today else { return OpenBar(bar: whole, gap: nil) }
        let width = LineWidth.now + Self.gap + Self.gap
        let hole = UprightMark(place: today, width: width, height: Self.mark, grid: grid)
        return OpenBar(bar: whole, gap: hole)
    }
}
