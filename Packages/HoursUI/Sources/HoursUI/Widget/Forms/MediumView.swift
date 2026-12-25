import HoursCore
import HoursScreen
import SwiftUI

/// The medium widget: the week, the month and the year, one below the other.
struct MediumView: View {
    private typealias Design = WidgetDesign.Medium

    /// The figures and the words.
    let page: WidgetPage
    /// Where things stand.
    let measures: WidgetMeasures
    @Environment(\.palette)
    private var palette

    /// Whether something stands beside the hours: the days on site, or why figures are absent.
    private var hasColumn: Bool {
        page.note != nil || page.rows.contains { $0.onSite != nil }
    }

    /// The rows with their feet.
    private var rows: [(row: WidgetPage.Row, foot: Double)] {
        Array(zip(page.rows, [Design.first, Design.second, Design.third]))
    }

    var body: some View {
        Board {
            if page.rows.isEmpty {
                if let note = page.note { cause(note) }
            } else {
                ForEach(rows, id: \.row.id) { row, foot in
                    MediumRow(
                        row: row,
                        foot: measures.height(of: foot),
                        age: row.id == .week ? page.age?.text : nil,
                        hasColumn: hasColumn,
                        hasNote: page.note != nil,
                        measures: measures,
                    )
                }
                hairlines
                if let note = page.note { besideHours(note) }
            }
        }
    }

    @ViewBuilder
    private var hairlines: some View {
        let line = Rectangle().fill(palette.color(of: .line))
        ForEach([Design.upperLevel, Design.lowerLevel], id: \.self) { level in
            line.fills(
                measures.grid.level(
                    measures.height(of: level),
                    from: measures.left,
                    to: measures.right,
                    width: LineWidth.hair,
                )
            )
        }
        if hasColumn {
            line.fills(
                measures.grid.upright(
                    measures.size.width - Design.line,
                    from: measures.height(of: Design.top),
                    to: measures.height(of: Design.bottom),
                    width: LineWidth.hair,
                )
            )
        }
    }

    /// The words in the column beside the hours.
    private func besideHours(_ note: WidgetPage.Note) -> some View {
        // The column is too narrow for the name of the calendar.
        Text(verbatim: note.short)
            .lineLimit(Design.lines)
            .lineSpacing(Design.leading)
            .lettering(WidgetDesign.Size.note, .regular, .soft)
            .minimumScaleFactor(WidgetDesign.Small.least)
            .multilineTextAlignment(.trailing)
            .stands(
                TextPlace(
                    foot: measures.height(of: Design.first),
                    left: measures.size.width - Design.onSite,
                    right: measures.right,
                    lean: .part(1),
                )
            )
    }

    /// The words that stand there alone.
    private func cause(_ note: WidgetPage.Note) -> some View {
        Text(verbatim: note.text)
            .lineLimit(WidgetDesign.Small.lines)
            .lettering(WidgetDesign.Size.name, .regular, .soft)
            .minimumScaleFactor(WidgetDesign.Small.least)
            .stands(measures.text(at: WidgetDesign.Small.figure))
    }
}
