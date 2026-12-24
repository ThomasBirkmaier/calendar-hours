import HoursScreen
import SwiftUI

/// The days on site of the week in words: the title, the rate and the days that it is made of.
struct WeekRate: View {
    /// What the week says.
    let week: WeekPage
    /// Where everything stands.
    let measures: HomeMeasures
    @Environment(\.palette)
    private var palette

    private var heights: Heights { measures.heights }
    private var columns: Columns { measures.columns }

    var body: some View {
        title
        rate
        if let split = week.split?.text.text {
            Text(verbatim: split)
                .lettering(HomeDesign.Size.small, .regular, .soft)
                .opacity(measures.share.part(of: HomeDesign.Week.splitComes))
                .stands(place(heights.line + HomeDesign.Week.split * measures.text, lean: 0))
        }
    }

    @ViewBuilder
    private var title: some View {
        let isOpen = week.rate.isOpen
        if let words = week.rateTitle {
            Text(verbatim: words)
                .lettering(HomeDesign.Size.small, .regular, .soft)
                .offset(x: isOpen ? -HomeDesign.Week.titleMoves : 0)
                .animation(.calm(Springs.frame), value: isOpen)
                .stands(place(heights.headline, lean: 1))
            Chevron(isOpen: true, rise: HomeDesign.Week.titleChevron * measures.text)
                .opacity(isOpen ? 1 : 0)
                .animation(.calm(Springs.frame), value: isOpen)
                .stands(
                    TextPlace(
                        foot: heights.headline,
                        left: columns.share,
                        right: columns.right,
                        lean: .around(columns.right - HomeDesign.Week.titleChevron),
                    )
                )
        }
    }

    @ViewBuilder
    private var rate: some View {
        if let percent = week.rate.percent.text {
            let isDash = week.rate.percent.content == nil
            FigureText(text: percent)
                .tracking(heights.shareSize * HomeDesign.Week.tracking)
                .font(.system(size: heights.shareSize, weight: .medium))
                .monospacedDigit()
                .lineLimit(1)
                .foregroundStyle(palette.color(of: isDash ? .soft : .ink))
                // The tracking behind the last letter would draw it over the edge.
                .padding(.trailing, -heights.shareSize * HomeDesign.Week.tracking)
                .offset(x: heights.shareSize * HomeDesign.Week.rateOver)
                .stands(place(heights.figure, lean: 1))
        }
    }

    /// Returns a place in the column of the days on site.
    private func place(_ foot: Double, lean: Double) -> TextPlace {
        TextPlace(foot: foot, left: columns.share, right: columns.right, lean: .part(lean))
    }
}
