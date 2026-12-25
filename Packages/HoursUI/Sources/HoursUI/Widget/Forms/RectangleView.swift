import HoursScreen
import SwiftUI

/// The rectangle on the Lock Screen: the hours of the week above the line of its days.
struct RectangleView: View {
    private typealias Design = WidgetDesign.Rectangle

    /// The figures and the words.
    let page: WidgetPage
    /// The size of the widget, in points.
    let size: CGSize
    /// The pixels of the screen.
    let grid: PixelGrid

    var body: some View {
        Board {
            if let row = page.rows.first {
                HStack(alignment: .firstTextBaseline, spacing: 0) {
                    Text(verbatim: row.name.title)
                        .lettering(WidgetDesign.Size.name, .semibold, .ink)
                    Spacer(minLength: WidgetDesign.Small.gap)
                    HoursText(
                        hours: row.hours,
                        size: WidgetDesign.Size.name,
                        tone: row.isFaint ? .soft : .ink,
                    )
                }
                .minimumScaleFactor(WidgetDesign.Small.least)
                .stands(place(Design.foot))
                if let week = row.week { line(week) }
            } else if let note = page.note {
                cause(note.text)
            }
        }
    }

    private func line(_ week: WeekLine) -> some View {
        WeekLineView(
            line: week,
            box: CGRect(
                x: Design.lineLeft,
                y: grid.edge(near: Design.line - Design.day.half),
                width: max(size.width - Design.lineLeft - Design.lineRight, 0),
                height: Design.day,
            ),
            hasLetters: true,
            grid: grid,
        )
        .fills(CGRect(origin: .zero, size: size))
    }

    private func cause(_ text: String) -> some View {
        Text(verbatim: text)
            .lineLimit(Design.lines)
            .lettering(WidgetDesign.Size.note, .regular, .soft)
            .minimumScaleFactor(WidgetDesign.Small.least)
            .stands(place(Design.note))
    }

    private func place(_ foot: Double) -> TextPlace {
        TextPlace(
            foot: foot,
            left: Design.side,
            right: size.width - Design.side,
            lean: .part(0),
        )
    }
}
