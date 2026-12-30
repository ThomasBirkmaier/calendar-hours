import HoursScreen
import SwiftUI

/// The rectangle on the Lock Screen: the hours of the week above the line of its days, and below it
/// the attendance rate for somebody who uses days on site, or the cause that withholds figures.
struct RectangleView: View {
    private typealias Design = WidgetDesign.Rectangle

    /// The figures and the words.
    let page: WidgetPage
    /// The size of the widget, in points.
    let size: CGSize
    /// The pixels of the screen.
    let grid: PixelGrid

    private var middle: Double { Double(size.height).half }

    var body: some View {
        Board {
            if let row = page.rows.first {
                if let note = page.note {
                    upper(row)
                    cause(note.short, lines: 1, at: middle + Design.lowerFoot)
                } else if let title = row.rateTitle, let onSite = row.onSite {
                    upper(row)
                    rate(onSite, title)
                } else {
                    hours(row, at: Design.foot)
                    if let week = row.week {
                        line(week, .letters, height: Design.day, at: Design.line)
                    }
                }
            } else if let note = page.note {
                cause(note.text, lines: Design.lines, at: Design.note)
            }
        }
    }

    /// The hours and the days, with room for a third line below them.
    @ViewBuilder
    private func upper(_ row: WidgetPage.Row) -> some View {
        hours(row, at: middle + Design.upperFoot)
        if let week = row.week {
            line(week, .low, height: Design.lowDay, at: middle + Design.middleLine)
        }
    }

    private func hours(_ row: WidgetPage.Row, at foot: Double) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(verbatim: row.name.title)
                .lettering(WidgetDesign.Size.name, .semibold, .ink)
            Spacer(minLength: WidgetDesign.Small.gap)
            HoursText(hours: row.hours, size: WidgetDesign.Size.name)
        }
        .minimumScaleFactor(WidgetDesign.Small.least)
        .stands(place(foot))
    }

    private func line(
        _ week: WeekLine,
        _ look: WeekLook,
        height: Double,
        at middle: Double,
    ) -> some View {
        WeekLineView(
            line: week,
            box: CGRect(
                x: Design.lineLeft,
                y: grid.edge(near: middle - height.half),
                width: max(size.width - Design.lineLeft - Design.lineRight, 0),
                height: height,
            ),
            look: look,
            grid: grid,
        )
        .fills(CGRect(origin: .zero, size: size))
    }

    private func rate(_ onSite: OnSiteFigures, _ title: String) -> some View {
        let percent = onSite.rate.percent
        return HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(verbatim: title).lettering(WidgetDesign.Size.name, .semibold, .ink)
            Spacer(minLength: WidgetDesign.Small.gap)
            Text(verbatim: percent.text ?? "")
                .lettering(
                    WidgetDesign.Size.name,
                    .semibold,
                    percent.content == nil ? .soft : .ink,
                )
        }
        .stands(place(middle + Design.lowerFoot))
    }

    private func cause(_ text: String, lines: Int, at foot: Double) -> some View {
        Text(verbatim: text)
            .lineLimit(lines)
            .lettering(WidgetDesign.Size.note, .regular, .soft)
            .minimumScaleFactor(WidgetDesign.Small.least)
            .stands(place(foot))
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
