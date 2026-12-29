import HoursScreen
import SwiftUI

/// The bar of the days on site, with the goal of a month.
struct RateBar: View {
    /// How thick the bar is at rest.
    static let thickness = 4.0

    private static let notch = 3.0

    /// How much of the bar is filled, from 0 to 1.
    let part: Double
    /// Where the goal stands, or nil when there is none.
    let goal: Double?
    /// How thick the bar is.
    let thickness: Double
    /// The pixels of the screen.
    let grid: PixelGrid
    /// Which attendance rate it shows.
    var rate = Light.Part.rates
    @Environment(\.palette)
    private var palette
    @Environment(\.light)
    private var light

    var body: some View {
        ZStack {
            Bar(part: 1, thickness: LineWidth.fine, grid: grid)
                .fill(palette.color(of: .home).opacity(light[rate]))
            // The line behind it is not seen through a bar that has stepped back.
            Bar(part: part, thickness: thickness, grid: grid)
                .fill(palette.ground.opacity(light[rate] < 1 ? 1 : 0))
            Bar(part: part, thickness: thickness, grid: grid)
                .fill(palette.color(of: .site).opacity(light[rate]))
            if let goal {
                Notches(
                    place: goal,
                    start: thickness.half + Notches.gap,
                    length: Self.notch,
                    grid: grid,
                )
                .fill(palette.color(of: .ink).opacity(light[.goal]))
            }
        }
        .animation(.calm(Springs.bar), value: part)
        .animation(.calm(Springs.bar), value: goal)
    }
}
