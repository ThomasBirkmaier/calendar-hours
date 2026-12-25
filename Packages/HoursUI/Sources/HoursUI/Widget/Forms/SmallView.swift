import HoursScreen
import SwiftUI

/// The small widget: a name, a large figure, its line, and a last line of words.
struct SmallView: View {
    private typealias Design = WidgetDesign.Small

    /// What it shows, or nil as long as a cause leaves all figures open.
    let glance: Glance?
    /// The cause that stands in the place of the figure, or nil.
    let cause: String?
    /// The cause or the age below the figure, in ever shorter forms, or nothing.
    let words: [String]
    /// Where things stand.
    let measures: WidgetMeasures
    @Environment(\.palette)
    private var palette

    var body: some View {
        Board {
            if let glance { name(glance) }
            if let glance, cause == nil {
                figure(glance)
                line(glance)
                if !words.isEmpty {
                    last(words, at: Design.words)
                } else if let foot = glance.foot {
                    last([foot], at: Design.foot)
                }
            } else if let cause {
                Text(verbatim: cause)
                    .lineLimit(Design.lines)
                    .lettering(WidgetDesign.Size.name, .regular, .soft)
                    .minimumScaleFactor(Design.least)
                    .stands(measures.text(at: Design.figure))
            }
        }
    }

    private func name(_ glance: Glance) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(verbatim: glance.name).lettering(WidgetDesign.Size.name, .semibold, .ink)
            if let subject = glance.subject {
                Text(verbatim: " " + subject).lettering(WidgetDesign.Size.name, .regular, .soft)
            }
        }
        .minimumScaleFactor(Design.least)
        .stands(measures.text(at: Design.name))
    }

    private func figure(_ glance: Glance) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(verbatim: glance.figure)
                .tracking(WidgetDesign.Size.tracking)
                .lettering(WidgetDesign.Size.figure, .medium, glance.isFaint ? .soft : .ink)
            if let unit = glance.unit {
                Text(verbatim: unit)
                    .lettering(WidgetDesign.Size.unit, .regular, .soft)
                    .padding(.leading, Design.gap - WidgetDesign.Size.tracking)
                    // In a week of a hundred hours the large figure gets smaller.
                    .layoutPriority(1)
            }
        }
        .minimumScaleFactor(Design.least)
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
    private func line(_ glance: Glance) -> some View {
        switch glance.line {
        case .week(let week):
            WeekLineView(
                line: week,
                box: line(at: Design.week, height: Design.day),
                hasLetters: false,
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

    private func last(_ forms: [String], at foot: Double) -> some View {
        FittingText(forms: forms).stands(measures.text(at: foot))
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
