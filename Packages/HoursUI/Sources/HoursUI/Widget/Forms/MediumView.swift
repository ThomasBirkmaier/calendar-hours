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

    var body: some View {
        let places = MediumPlaces.of(page)
        Board {
            if page.rows.isEmpty {
                if let note = page.note {
                    OnlyNote(
                        note: note,
                        foot: Design.first,
                        rails: [Design.rail],
                        measures: measures,
                    )
                }
            } else {
                ForEach(Array(zip(page.rows, places.rows)), id: \.0.id) { row, place in
                    WidgetRow(
                        row: row,
                        place: place,
                        age: row.id == .week ? page.age?.text : nil,
                        hasColumn: places.hasColumn,
                        hasNote: page.note != nil,
                        measures: measures,
                    )
                }
                hairlines(places)
                if let note = page.note {
                    if let foot = places.note { below(note, at: foot) } else { besideHours(note) }
                }
            }
        }
    }

    @ViewBuilder
    private func hairlines(_ places: MediumPlaces) -> some View {
        let line = Rectangle().fill(palette.color(of: .line))
        ForEach(places.levels, id: \.self) { level in
            line.fills(
                measures.grid.level(
                    measures.height(of: level),
                    from: measures.left,
                    to: measures.right,
                    width: LineWidth.hair,
                )
            )
        }
        if places.hasColumn {
            line.fills(
                measures.grid.upright(
                    measures.right - Design.line,
                    from: measures.height(of: Design.top),
                    to: measures.height(of: Design.bottom),
                    width: LineWidth.hair,
                )
            )
        }
    }

    /// The words in a line of their own below the rows, with room for the role of the calendar.
    private func below(_ note: WidgetPage.Note, at foot: Double) -> some View {
        Text(verbatim: note.text)
            .lettering(WidgetDesign.Size.note, .regular, .soft)
            .minimumScaleFactor(WidgetDesign.Small.least)
            .stands(measures.text(at: foot))
    }

    /// The words in the column beside the hours.
    private func besideHours(_ note: WidgetPage.Note) -> some View {
        // The column is too narrow for the role of the calendar.
        Text(verbatim: note.short)
            .lineLimit(Design.lines)
            .lineSpacing(Design.leading)
            .lettering(WidgetDesign.Size.note, .regular, .soft)
            .minimumScaleFactor(WidgetDesign.Small.least)
            .multilineTextAlignment(.trailing)
            .stands(
                TextPlace(
                    foot: measures.height(of: Design.first),
                    left: measures.right - Design.onSite,
                    right: measures.right,
                    lean: .part(1),
                )
            )
    }
}
