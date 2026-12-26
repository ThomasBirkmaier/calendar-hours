import HoursScreen
import SwiftUI

/// The days on site of the week in words: the title, the rate and the days that it is made of.
struct WeekRate: View {
    /// The words above the rate.
    let title: String
    /// The days on site.
    let onSite: OnSiteFigures
    /// Whether these days are open, or still go.
    let isOpen: Bool
    /// Where everything stands.
    let measures: HomeMeasures
    @Environment(\.palette)
    private var palette

    private var heights: Heights { measures.heights }
    private var columns: Columns { measures.columns }
    /// How far the sign behind the title has come, for which the title goes to the left.
    ///
    /// Both go with the frame, which comes and goes with the days. In the column of a window the
    /// sign stands behind the split, because the large figure takes the place of the title.
    private var sign: Double {
        if measures.hasTitleBar { return measures.besideSign / HomeDesign.Week.titleMoves }
        return isOpen ? measures.share.part(of: 0...1) : 0
    }

    var body: some View {
        headline
        rate
        if let split = onSite.split?.text.text {
            SplitText(text: split, hasSign: measures.hasTitleBar && isOpen)
                .opacity(measures.share.part(of: HomeDesign.Week.splitComes))
                .stands(place(heights.line + HomeDesign.Week.split * measures.text, lean: 0))
        }
    }

    @ViewBuilder
    private var headline: some View {
        Text(verbatim: title)
            .lettering(HomeDesign.Size.small, .regular, .soft)
            .offset(x: -HomeDesign.Week.titleMoves * sign)
            .animation(.calm(Springs.sign), value: isOpen)
            .opacity(measures.strengthOfTitle * measures.rateTitle)
            .stands(place(heights.headline, lean: 1))
        Chevron(isOpen: true, rise: HomeDesign.Week.titleChevron * measures.text)
            .opacity(sign)
            .animation(.calm(Springs.sign), value: isOpen)
            .opacity(measures.strengthOfNotes)
            .stands(
                TextPlace(
                    foot: heights.headline,
                    left: columns.share,
                    right: columns.shareEnd,
                    lean: .around(columns.shareEnd - HomeDesign.Week.titleChevron),
                )
            )
    }

    @ViewBuilder
    private var rate: some View {
        if let percent = onSite.rate.percent.text {
            let isDash = onSite.rate.percent.content == nil
            let size = heights.shareSize * (1 - measures.lining)
            FigureText(text: percent, number: onSite.rate.part)
                .tracking(size * HomeDesign.Week.tracking)
                .font(.system(size: heights.shareSize, weight: .medium))
                .monospacedDigit()
                // “100%” can be wider than the column, and is never cut.
                .fixedSize()
                .foregroundStyle(palette.color(of: isDash ? .soft : .ink))
                // The tracking behind the last letter would draw it over the edge.
                .padding(.trailing, -size * HomeDesign.Week.tracking)
                .offset(x: size * HomeDesign.Week.rateOver)
                .stands(place(heights.figure, lean: 1))
        }
    }

    /// Returns a place in the column of the days on site.
    private func place(_ foot: Double, lean: Double) -> TextPlace {
        TextPlace(foot: foot, left: columns.share, right: columns.shareEnd, lean: .part(lean))
    }
}
