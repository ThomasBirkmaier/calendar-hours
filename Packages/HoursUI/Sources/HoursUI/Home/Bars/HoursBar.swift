import HoursScreen
import SwiftUI

/// The bar below the hours of a month or a year, with its target and today.
struct HoursBar: View {
    /// How far the rail goes when there is no target, as a part of the width.
    nonisolated static let rail = 0.94

    static let thickness = 4.0
    /// The length of the mark of today, and how far the bar is open on both sides of it.
    static let mark = 12.0
    static let gap = 1.5

    private static let notch = 2.8

    /// What the bar shows, in parts of the width.
    let line: HoursLine
    /// Where the target stands today, or nil in another month or year.
    let today: Double?
    /// The pixels of the screen.
    let grid: PixelGrid
    @Environment(\.palette)
    private var palette

    var body: some View {
        ZStack {
            Bar(part: line.target ?? Self.rail, thickness: LineWidth.fine, grid: grid)
                .fill(palette.color(of: .rail))
            Bar(part: line.filled, thickness: Self.thickness, grid: grid)
                .fill(palette.color(of: .ink))
            if let target = line.target {
                Notches(
                    place: target,
                    start: Self.thickness.half + Notches.gap,
                    length: Self.notch,
                    grid: grid,
                )
                .fill(palette.color(of: .ink))
            }
            if let today {
                UprightMark(
                    place: today,
                    width: LineWidth.now + Self.gap + Self.gap,
                    height: Self.thickness,
                    grid: grid,
                )
                .fill(palette.ground)
                UprightMark(place: today, width: LineWidth.now, height: Self.mark, grid: grid)
                    .fill(palette.color(of: .now))
            }
        }
        .animation(.calm(Springs.bar), value: line)
        .animation(.calm(Springs.bar), value: today)
    }
}
