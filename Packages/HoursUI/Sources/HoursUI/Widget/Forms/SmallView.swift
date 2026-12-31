import HoursScreen
import SwiftUI

/// The small widget: a name, a large figure, its line, and a last line of words.
struct SmallView: View {
    private typealias Design = WidgetDesign.Small

    /// The figure and the words.
    let page: WidgetPage
    /// Where things stand.
    let measures: WidgetMeasures
    @Environment(\.palette)
    private var palette

    var body: some View {
        Board {
            if let glance = page.glance {
                name(glance)
                figure(glance)
                line(glance)
                // There is no room for the role of a missing calendar.
                if let words = page.note?.short ?? page.age?.text {
                    last(words, at: Design.words)
                } else if let foot = glance.foot {
                    last(foot, at: Design.foot)
                }
            } else if let note = page.note {
                OnlyNote(note: note, foot: Design.name, rails: [Design.week], measures: measures)
            }
        }
    }

    private func name(_ glance: WidgetPage.Glance) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(verbatim: glance.name).lettering(WidgetDesign.Size.name, .semibold, .ink)
            if let subject = glance.subject {
                Text(verbatim: " " + subject).lettering(WidgetDesign.Size.name, .regular, .soft)
            }
        }
        .minimumScaleFactor(Design.least)
        .stands(measures.text(at: Design.name))
    }

    private func figure(_ glance: WidgetPage.Glance) -> some View {
        WidgetFigure(
            text: glance.figure ?? "",
            number: nil,
            unit: glance.unit,
            isFaint: glance.isFaint,
            look: .small,
        )
        .stands(
            TextPlace(
                foot: measures.height(of: Design.figure),
                left: measures.left - Design.over,
                right: measures.right,
                lean: .part(0),
            )
        )
    }

    @ViewBuilder
    private func line(_ glance: WidgetPage.Glance) -> some View {
        switch glance.line {
        case .week(let week):
            WeekLineView(
                line: week,
                box: line(at: Design.week, height: Design.day),
                look: .plain,
                grid: measures.grid,
            )
            .fills(CGRect(origin: .zero, size: measures.size))
        case .hours(let hours):
            LaneView(
                lane: Lane(hours, today: nil),
                look: .hours,
                bar: palette.color(of: .ink),
                rail: palette.color(of: .rail),
                grid: measures.grid,
            )
            .fills(line(at: Design.bar, height: LaneLook.hours.height))
        case .onSite(let onSite):
            LaneView(
                lane: Lane(onSite),
                look: .largeRate,
                bar: palette.color(of: .site),
                rail: palette.color(of: .home),
                grid: measures.grid,
            )
            .fills(line(at: Design.bar, height: LaneLook.largeRate.height))
        case nil:
            EmptyView()
        }
    }

    private func last(_ text: String, at foot: Double) -> some View {
        Text(verbatim: text)
            .lettering(WidgetDesign.Size.note, .regular, .soft)
            .minimumScaleFactor(Design.least)
            .stands(measures.text(at: foot))
    }

    private func line(at drawn: Double, height: Double) -> CGRect {
        measures.line(
            at: measures.height(of: drawn),
            height: height,
            from: measures.left,
            to: measures.right,
        )
    }
}
