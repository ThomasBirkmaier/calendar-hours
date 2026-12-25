import HoursCore
import HoursScreen
import SwiftUI

/// The row of a week, a month or a year in the medium widget.
struct MediumRow: View {
    private typealias Design = WidgetDesign.Medium

    /// The figures.
    let row: WidgetPage.Row
    /// Where its texts and its line stand in the widget that was drawn.
    let place: MediumPlaces.Row
    /// How old the figures are, or nil.
    let age: String?
    /// Whether something stands beside the hours, and whether there are words that say why figures
    /// are absent.
    let hasColumn: Bool
    let hasNote: Bool
    /// Where things stand.
    let measures: WidgetMeasures
    @Environment(\.palette)
    private var palette

    private var width: Double { measures.size.width }
    private var foot: Double { measures.height(of: place.foot) }
    /// The middle of the line, which keeps its distance from the texts in a widget of any size.
    private var middle: Double? { place.line.map { foot + $0 - place.foot } }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Design.age) {
            MediumName(name: row.name.title, age: age)
                .frame(maxWidth: .infinity, alignment: .leading)
            HoursText(hours: row.hours, size: WidgetDesign.Size.name).layoutPriority(1)
        }
        .minimumScaleFactor(WidgetDesign.Small.least)
        .stands(
            TextPlace(
                foot: foot,
                left: measures.left,
                right: hasColumn ? width - Design.hours : measures.right,
                lean: .part(0),
            )
        )
        if let middle {
            line(at: middle)
            if let onSite = row.onSite, !hasNote { rate(onSite, at: middle) }
        }
    }

    @ViewBuilder
    private func line(at middle: Double) -> some View {
        let right = hasColumn ? width - Design.bars : measures.right
        if let week = row.week {
            WeekLineView(
                line: week,
                box: measures.line(
                    at: middle,
                    height: hasColumn ? Design.day : Design.dayAlone,
                    from: measures.left,
                    to: right,
                ),
                hasLetters: !hasColumn,
                grid: measures.grid,
            )
            .fills(CGRect(origin: .zero, size: measures.size))
        } else if let hours = row.line {
            LaneView(
                lane: Lane(hours, today: row.upToToday),
                look: .hours,
                bar: palette.color(of: .ink),
                rail: palette.color(of: .rail),
                grid: measures.grid,
            )
            .fills(box(.hours, at: middle, from: measures.left, to: right))
        }
    }

    @ViewBuilder
    private func rate(_ onSite: OnSiteFigures, at middle: Double) -> some View {
        let left = width - Design.onSite
        if let rate = onSite.rate.percent.text {
            Text(verbatim: rate)
                .lettering(
                    WidgetDesign.Size.name,
                    .semibold,
                    onSite.rate.percent.content == nil ? .soft : .ink,
                )
                .stands(TextPlace(foot: foot, left: left, right: measures.right, lean: .part(1)))
        }
        LaneView(
            lane: Lane(onSite),
            look: .rate,
            bar: palette.color(of: .site),
            rail: palette.color(of: .home),
            grid: measures.grid,
        )
        .fills(box(.rate, at: middle, from: left, to: measures.right))
    }

    private func box(
        _ look: LaneLook,
        at middle: Double,
        from left: Double,
        to right: Double,
    ) -> CGRect {
        measures.line(at: middle, height: look.height, from: left, to: right)
    }
}
