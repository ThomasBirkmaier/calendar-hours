import HoursScreen
import SwiftUI

/// The hairlines between the rows and between the hours and the days on site.
struct Hairlines: View {
    /// What an upright line keeps free above and below it in the row of a month or a year.
    private static let air = 12.0

    /// Whether there is a column of days on site.
    let hasRate: Bool
    /// The other calendars that stand on the screen, or nil when there are none.
    let others: OtherCalendars?
    /// Whether the key of the signs of the days stands in their place.
    let hasKey: Bool
    /// Where everything stands.
    let measures: HomeMeasures
    @Environment(\.palette)
    private var palette

    private var heights: Heights { measures.heights }
    private var line: some View { Rectangle().fill(palette.color(of: .line)) }

    /// Whether something stands in the place of the other calendars.
    private var hasOthers: Bool { others != nil || hasKey }

    var body: some View {
        let lines = measures.linesOfOthers
        level(measures.headOfLines, in: measures.columns).opacity(measures.strengthOfHead)
        level(heights.month.top, in: measures.month.columns)
            // Beside the week, the month has no line above it.
            .opacity(heights.month.seen * (1 - heights.month.stacked))
        level(heights.year.top, in: measures.year.columns)
        // They go with what stands below them, because the strip comes to its place.
        ForEach(lines.indices, id: \.self) { index in
            level(lines[index], from: measures.others.left, to: measures.others.right)
                .opacity(hasOthers ? measures.strengthOfLine(of: others) : 0)
                .animation(.calm(Springs.sign), value: hasOthers)
        }
        upright(
            at: measures.columns.line,
            from: measures.besideWeek.lowerBound,
            to: measures.besideWeek.upperBound,
        )
        .opacity(measures.columns.seen * measures.strengthOfBars)
        upright(in: measures.month)
        upright(in: measures.year)
    }

    private func level(_ height: Double, in columns: Columns) -> some View {
        level(height, from: columns.left, to: columns.right)
    }

    private func level(_ height: Double, from left: Double, to right: Double) -> some View {
        line.fills(
            measures.grid.level(height, from: left, to: right, width: LineWidth.hair)
        )
    }

    private func upright(in place: PeriodPlace) -> some View {
        upright(
            at: place.columns.line,
            from: place.heights.top + Self.air,
            to: place.heights.bottom - Self.air,
        )
        .opacity(place.columns.seen * place.heights.seen * measures.strengthOfPeriodUprights)
    }

    private func upright(at middle: Double, from top: Double, to foot: Double) -> some View {
        Fading(value: hasRate ? foot : nil, isInstant: measures.movesDaysOnSite) { _ in line }
            .fills(
                measures.grid.upright(
                    middle,
                    from: top,
                    to: foot,
                    width: LineWidth.hair,
                )
            )
    }
}
