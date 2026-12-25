import HoursCore
import HoursScreen
import SwiftUI

/// The row of a week, a month or a year in the medium widget.
struct MediumRow: View {
    private typealias Design = WidgetDesign.Medium

    /// The figures.
    let row: WidgetPage.Row
    /// The foot of the texts.
    let foot: Double
    /// How old the figures are, or nil.
    let age: String?
    /// Whether something stands beside the hours, and whether it is words.
    let hasColumn: Bool
    let hasNote: Bool
    /// Where things stand.
    let measures: WidgetMeasures
    @Environment(\.palette)
    private var palette

    private var width: Double { measures.size.width }
    private var middle: Double { foot + (row.id == .week ? Design.week : Design.bar) }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(verbatim: row.name.title).lettering(WidgetDesign.Size.name, .semibold, .ink)
            if let age {
                Text(verbatim: age)
                    .lettering(WidgetDesign.Size.note, .regular, .soft)
                    .padding(.leading, Design.age)
            }
            Spacer(minLength: Design.age)
            HoursText(
                hours: row.hours,
                size: WidgetDesign.Size.name,
                tone: row.isFaint ? .soft : .ink,
            )
            .layoutPriority(1)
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
        line
        if let onSite = row.onSite, !hasNote { rate(onSite) }
    }

    @ViewBuilder
    private var line: some View {
        let right = hasColumn ? width - Design.bars : measures.right
        if let week = row.week {
            WeekLineView(
                line: week,
                box: measures.line(
                    at: middle,
                    height: Design.day,
                    from: measures.left,
                    to: right,
                ),
                hasLetters: false,
                grid: measures.grid,
            )
            .fills(CGRect(origin: .zero, size: measures.size))
        } else if let hours = row.line {
            LaneView(
                lane: Lane(hours, today: row.upToToday),
                look: .hours,
                bar: palette.color(of: .ink),
                rail: palette.rail,
                grid: measures.grid,
            )
            .fills(box(.hours, from: measures.left, to: right))
        }
    }

    @ViewBuilder
    private func rate(_ onSite: OnSiteFigures) -> some View {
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
        .fills(box(.rate, from: left, to: measures.right))
    }

    private func box(_ look: LaneLook, from left: Double, to right: Double) -> CGRect {
        measures.line(at: middle, height: look.height, from: left, to: right)
    }
}
