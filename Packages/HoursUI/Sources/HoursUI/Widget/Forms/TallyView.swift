import HoursScreen
import SwiftUI

/// The round widget with several periods: what the figures mean, and below it one line for each.
struct TallyView: View {
    private typealias Design = WidgetDesign.Tally

    /// The figures.
    let tally: WidgetPage.Tally
    /// The size of the widget, in points.
    let size: CGSize

    private var center: Double { Double(size.width).half }
    private var middle: Double { Double(size.height).half }
    private var hasTwo: Bool { tally.entries.count == Design.few }

    var body: some View {
        Board {
            Text(verbatim: tally.subject)
                .lettering(hasTwo ? Design.subjectOfTwo : Design.subjectOfThree, .regular, .soft)
                .stands(
                    place(
                        hasTwo ? Design.subjectFootOfTwo : Design.subjectFootOfThree,
                        lean: 1.0.half,
                    )
                )
            ForEach(Array(tally.entries.enumerated()), id: \.element.id) { index, entry in
                line(entry).stands(place(foot(of: index), lean: 0))
            }
        }
    }

    /// Returns how far the foot of a line stands below the middle.
    private func foot(of index: Int) -> Double {
        hasTwo
            ? Design.footOfTwo + Double(index) * Design.stepOfTwo
            : Design.footOfThree + Double(index) * Design.stepOfThree
    }

    private func line(_ entry: WidgetPage.Tally.Entry) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(verbatim: entry.letter).lettering(Design.letter, .regular, .soft)
            Spacer(minLength: Design.gap)
            Text(verbatim: entry.figure ?? "")
                .lettering(
                    hasTwo ? Design.figureOfTwo : Design.figureOfThree,
                    .semibold,
                    entry.isFaint ? .soft : .ink,
                )
                .minimumScaleFactor(WidgetDesign.Circle.least)
        }
    }

    private func place(_ foot: Double, lean: Double) -> TextPlace {
        TextPlace(
            foot: middle + foot,
            left: center - Design.left,
            right: center + Design.right,
            lean: .part(lean),
        )
    }
}
