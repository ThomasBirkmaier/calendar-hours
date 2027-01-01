import HoursScreen
import SwiftUI

/// A week of the widget of seven weeks: its column with its name below it.
///
/// It is one view below the glass and beside it, so that after a tap its tones change softly.
struct WeekColumn: View {
    private typealias Design = WeeksDesign.Column

    /// The week.
    let week: WidgetPage.Week
    /// The middle of its column.
    let middle: Double
    /// Where things stand.
    let measures: WidgetMeasures
    @Environment(\.palette)
    private var palette

    private var site: Color {
        week.isRead ? palette.color(of: .ink) : WeeksTone.site.color(in: palette)
    }
    private var home: Color {
        (week.isRead ? WeeksTone.homeOnGlass : .home).color(in: palette)
    }

    var body: some View {
        Board {
            if let line = week.line {
                column(ColumnBoxes(line, around: middle, on: measures.grid))
                if week.isRead, let target = line.target { notches(at: target) }
            } else if !week.reasons.isEmpty {
                Circle().fill(site).fills(dot)
            }
            Text(verbatim: week.label)
                .lettering(Design.nameSize, weight, tone)
                .minimumScaleFactor(WidgetDesign.Small.least)
                .stands(name)
        }
    }

    /// What stands for a week that is off as a whole.
    private var dot: CGRect {
        CGRect(
            x: middle - Design.dot.half,
            y: Design.foot - Design.dot,
            width: Design.dot,
            height: Design.dot,
        )
    }

    private var weight: Font.Weight { week.isNow || week.isRead ? .semibold : .regular }
    private var tone: Tone {
        if week.isNow { return .now }
        return week.isRead ? .ink : .soft
    }
    private var name: TextPlace {
        let room = WeeksDesign.Glass.width.half
        return TextPlace(
            foot: Design.name,
            left: middle - room,
            right: middle + room,
            lean: .part(1.0.half),
        )
    }

    @ViewBuilder
    private func column(_ boxes: ColumnBoxes) -> some View {
        let inner = boxes.isParted ? Design.innerCorner : Design.corner
        if let box = boxes.home {
            let form = form(of: box, top: Design.corner, foot: inner)
            if palette.hasMoreContrast {
                form.strokeBorder(home, lineWidth: measures.grid.width(LineWidth.plain)).fills(box)
            } else {
                form.fill(home).fills(box)
            }
        }
        if let box = boxes.site {
            form(of: box, top: inner, foot: Design.corner).fill(site).fills(box)
        }
    }

    /// The marks at both sides of the column where the target hours end.
    private func notches(at target: Double) -> some View {
        ForEach([-1.0, 1], id: \.self) { side in
            let near = middle + side * (Design.width.half + WeeksDesign.Target.start)
            let far = near + side * WeeksDesign.Target.notch
            Rectangle()
                .fill(palette.color(of: .ink))
                .fills(
                    measures.grid.level(
                        WeeksDesign.top(of: target),
                        from: min(near, far),
                        to: max(near, far),
                        width: LineWidth.target,
                    )
                )
        }
    }

    /// Returns the form of a part of the column, whose corners fit into a low one as well.
    private func form(of box: CGRect, top: Double, foot: Double) -> UnevenRoundedRectangle {
        let most = Double(box.height).half
        let (above, below) = (min(top, most), min(foot, most))
        return UnevenRoundedRectangle(
            topLeadingRadius: above,
            bottomLeadingRadius: below,
            bottomTrailingRadius: below,
            topTrailingRadius: above,
            style: .circular,
        )
    }
}
