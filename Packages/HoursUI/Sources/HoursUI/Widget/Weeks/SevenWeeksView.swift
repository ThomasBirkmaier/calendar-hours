import HoursScreen
import SwiftUI

/// The calm large widget: one week as a large number, and below it seven weeks as columns with the
/// glass over the one that is read.
struct SevenWeeksView: View {
    private typealias Design = WeeksDesign

    /// The figures and the words.
    let page: WidgetPage
    /// Where things stand.
    let measures: WidgetMeasures
    @Environment(\.palette)
    private var palette

    private var whole: CGRect { CGRect(origin: .zero, size: measures.size) }

    var body: some View {
        Board {
            if let glass = page.glass, let index = page.weeks.firstIndex(where: \.isRead) {
                target
                GlassPane(grid: measures.grid, corner: Design.Glass.corner)
                    .fills(Design.glass(over: index, in: measures))
                columns
                WeeksHead(
                    glass: glass,
                    days: page.days,
                    reasons: page.weeks[index].reasons,
                    note: page.note,
                    measures: measures,
                )
                WeeksFoot(rows: page.rows, measures: measures)
            } else if let note = page.note {
                OnlyNote(
                    note: note,
                    foot: Design.Head.name,
                    rails: Design.rails,
                    measures: measures,
                )
            }
        }
        .accessibilityHidden(true)
        .overlay { WeeksTouch(page: page, measures: measures) }
    }

    /// The line of the target hours.
    private var target: some View {
        TargetLine(targets: page.weeks.map { $0.line?.target }, measures: measures)
            .stroke(
                WeeksTone.target.color(in: palette),
                lineWidth: measures.grid.width(LineWidth.fine),
            )
            .fills(whole)
    }

    private var columns: some View {
        ForEach(Array(page.weeks.enumerated()), id: \.element.id) { index, week in
            WeekColumn(
                week: week,
                middle: Design.middle(of: index, in: measures),
                measures: measures,
            )
            .fills(whole)
        }
    }
}
