import HoursScreen
import SwiftUI

/// The hairlines between the rows and between the hours and the days on site.
struct Hairlines: View {
    /// From the headline to the upper end of the upright line of the week, and from the line of the
    /// week to its foot.
    private static let head = 14.0
    private static let foot = 32.0
    /// What an upright line keeps free above and below it in the row of a month or a year.
    private static let air = 12.0

    /// Whether there is a column of days on site.
    let hasRate: Bool
    /// The other calendars that stand on the screen, or nil when there are none.
    let others: OtherCalendars?
    /// Where everything stands.
    let measures: HomeMeasures
    @Environment(\.palette)
    private var palette

    private var heights: Heights { measures.heights }
    private var line: some View { Rectangle().fill(palette.color(of: .line)) }

    var body: some View {
        level(measures.headOfLines).opacity(measures.strengthOfHead)
        level(heights.month.top)
        level(heights.year.top)
        // It goes with the line below it, because the strip comes to its place.
        level(heights.others)
            .opacity(others == nil ? 0 : measures.strengthOfLine(of: others))
            .animation(.calm(Springs.sign), value: others == nil)
        upright(from: heights.headline + Self.head * measures.text, to: footOfWeek)
        upright(from: heights.month.top + Self.air, to: heights.month.bottom - Self.air)
        upright(from: heights.year.top + Self.air, to: heights.year.bottom - Self.air)
    }

    /// With the week open, the line ends beside the figures.
    private var footOfWeek: Double {
        (heights.line + Self.foot * measures.text)
            .mixed(with: heights.figure, measures.opening.part(of: 0...1))
    }

    private func level(_ height: Double) -> some View {
        line.fills(
            measures.grid.level(
                height,
                from: measures.columns.left,
                to: measures.columns.right,
                width: LineWidth.hair,
            )
        )
    }

    private func upright(from top: Double, to foot: Double) -> some View {
        Fading(value: hasRate ? foot : nil, isInstant: measures.movesDaysOnSite) { _ in line }
            .opacity(measures.strengthOfBars)
            .fills(
                measures.grid.upright(
                    measures.columns.line,
                    from: top,
                    to: foot,
                    width: LineWidth.hair,
                )
            )
    }
}
