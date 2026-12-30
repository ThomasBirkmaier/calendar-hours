import HoursScreen
import SwiftUI

/// The round widget of the week: a figure, a short bar and a word, all of them in the middle, or
/// below the figure the cause that withholds its target.
///
/// Nothing lies behind them, because the figure and the word are wider than a circle at their
/// height.
struct CircleView: View {
    private typealias Design = WidgetDesign.Circle

    /// The figure and the words.
    let page: WidgetPage
    /// The size of the widget, in points.
    let size: CGSize
    /// The pixels of the screen.
    let grid: PixelGrid
    @Environment(\.palette)
    private var palette

    private var center: Double { Double(size.width).half }
    private var middle: Double { Double(size.height).half }
    private var line: CGRect {
        let height = LaneLook.round.height
        return CGRect(
            x: grid.edge(near: center - Design.width.half),
            y: grid.edge(near: middle + Design.line) - height.half,
            width: Design.width,
            height: height,
        )
    }

    var body: some View {
        ZStack {
            if let glance = page.glance {
                figures(glance)
            } else if let note = page.note {
                Text(verbatim: note.short)
                    .lineLimit(Design.lines)
                    .lettering(WidgetDesign.Size.note, .semibold, .ink)
                    .minimumScaleFactor(Design.least)
                    .multilineTextAlignment(.center)
                    .frame(width: Design.cause)
                    .frame(width: size.width, height: size.height)
            }
        }
    }

    private func figures(_ glance: WidgetPage.Glance) -> some View {
        Board {
            Text(verbatim: glance.figure ?? "")
                .tracking(Design.tracking)
                .lettering(Design.figure, .semibold, glance.isFaint ? .soft : .ink)
                .minimumScaleFactor(Design.least)
                .stands(place(Design.figureFoot))
            if let cause = glance.cause {
                Text(verbatim: cause)
                    .lineLimit(Design.lines)
                    .lettering(WidgetDesign.Size.note, .regular, .soft)
                    .minimumScaleFactor(Design.least)
                    .multilineTextAlignment(.center)
                    .stands(place(Design.causeFoot, width: Design.cause))
            } else {
                rest(glance)
            }
        }
    }

    @ViewBuilder
    private func rest(_ glance: WidgetPage.Glance) -> some View {
        if let lane = glance.lane {
            LaneView(
                lane: lane,
                look: .round,
                bar: palette.color(of: .ink),
                rail: .primary.opacity(Design.rail),
                grid: grid,
            )
            .fills(line)
        }
        if let label = glance.label {
            Text(verbatim: label)
                .lettering(WidgetDesign.Size.note, .regular, .soft)
                .minimumScaleFactor(Design.least)
                .stands(place(Design.labelFoot))
        }
    }

    private func place(_ foot: Double, width: Double = Design.text) -> TextPlace {
        TextPlace(
            foot: middle + foot,
            left: center - width.half,
            right: center + width.half,
            lean: .part(1.0.half),
        )
    }
}
