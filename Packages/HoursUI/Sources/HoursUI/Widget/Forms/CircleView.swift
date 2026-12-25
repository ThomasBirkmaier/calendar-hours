import HoursScreen
import SwiftUI

/// The round widget: a figure, a short bar and a word, all of them in the middle.
struct CircleView: View {
    private typealias Design = WidgetDesign.Circle

    /// What it shows, or nil as long as a cause leaves all figures open.
    let glance: Glance?
    /// The cause that stands in the place of everything, or nil.
    let cause: String?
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
            CircleGround()
            if let cause {
                Text(verbatim: cause)
                    .lineLimit(Design.lines)
                    .lettering(WidgetDesign.Size.note, .semibold, .ink)
                    .minimumScaleFactor(Design.least)
                    .multilineTextAlignment(.center)
                    .frame(width: Design.cause)
            } else if let glance {
                figures(glance)
            }
        }
    }

    private func figures(_ glance: Glance) -> some View {
        Board {
            Text(verbatim: glance.figure)
                .tracking(Design.tracking)
                .lettering(Design.figure, .semibold, glance.isFaint ? .soft : .ink)
                .minimumScaleFactor(Design.least)
                .stands(place(Design.figureFoot))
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
    }

    private func place(_ foot: Double) -> TextPlace {
        TextPlace(
            foot: middle + foot,
            left: center - Design.text.half,
            right: center + Design.text.half,
            lean: .part(1.0.half),
        )
    }
}
