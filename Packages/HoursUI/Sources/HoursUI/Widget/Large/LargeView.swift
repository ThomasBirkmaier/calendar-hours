import HoursScreen
import SwiftUI

/// The large widget: a week on its glass, the weeks before it as a list, the month and the year.
struct LargeView: View {
    private typealias Design = LargeDesign

    /// The figures and the words.
    let page: WidgetPage
    /// Where things stand.
    let measures: WidgetMeasures
    @Environment(\.palette)
    private var palette

    private var whole: CGRect { CGRect(origin: .zero, size: measures.size) }
    private var pane: CGRect { Design.glass(in: measures.size) }
    /// Whether the days on site stand beside the hours, where a cause can withhold them.
    private var hasRates: Bool { page.note == nil && page.rows.contains { $0.onSite != nil } }

    /// The heights of the level hairlines: above the month, above the year, and above the present
    /// week in the list, which stands apart from the weeks before the one that is read.
    private var levels: [Double] {
        let present = page.weeks.filter { $0.isNow && $0.place != .glass }
        return [Design.Foot.upper, Design.Foot.lower]
            + present.map { Design.middle(of: $0.place) - Design.List.pitch.half }
    }

    var body: some View {
        Board {
            GlassPane(grid: measures.grid).fills(pane)
            if let glass = page.glass, let read = page.weeks.first {
                seam
                ForEach(page.weeks) { week in
                    LargeWeek(week: week, measures: measures).fills(whole)
                }
                GlassTexts(glass: glass, week: read, note: page.note, measures: measures)
                periods
                hairlines
            } else if let note = page.note {
                OnlyNote(
                    note: note,
                    foot: Design.Glass.name,
                    rails: Design.rails,
                    measures: measures,
                )
            }
        }
        .accessibilityHidden(true)
        .overlay { LargeTouch(page: page, measures: measures) }
    }

    /// The first week of the list once more, flat, where the glass bends the light at its foot.
    @ViewBuilder
    private var seam: some View {
        if let next = page.weeks.first(where: { $0.place == .row(0) }) {
            LargeWeek(week: next, measures: measures)
                .id(next.id)
                .scaleEffect(
                    x: 1,
                    y: Design.Seam.part,
                    anchor: UnitPoint(x: 0, y: (pane.maxY - Design.Seam.height) / whole.height),
                )
                .opacity(Design.Seam.strength)
                .mask(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: Design.Glass.corner, style: .continuous)
                        .frame(width: pane.width, height: pane.height)
                        .offset(x: pane.minX, y: pane.minY)
                }
                .fills(whole)
        }
    }

    /// The month and the year.
    private var periods: some View {
        ForEach(Array(zip(page.rows, Design.Foot.rows)), id: \.0.id) { row, place in
            WidgetRow(
                row: row,
                place: place,
                age: nil,
                hasColumn: hasRates,
                hasNote: page.note != nil,
                measures: measures,
            )
        }
    }

    @ViewBuilder
    private var hairlines: some View {
        let line = Rectangle().fill(palette.color(of: .line))
        ForEach(levels, id: \.self) { level in
            line.fills(
                measures.grid.level(
                    level,
                    from: measures.left,
                    to: measures.right,
                    width: LineWidth.hair,
                )
            )
        }
        if hasRates {
            line.fills(
                measures.grid.upright(
                    measures.right - WidgetDesign.Medium.line,
                    from: Design.Foot.upright.lowerBound,
                    to: Design.Foot.upright.upperBound,
                    width: LineWidth.hair,
                )
            )
        }
    }
}
