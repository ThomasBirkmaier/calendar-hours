import HoursScreen
import SwiftUI

/// The days on site of a month or a year in words: the rate, the days that it is made of, and those
/// that a month still needs.
struct PeriodRate: View {
    /// From the end of the split to the middle of the chevron, and how far this stands above the
    /// foot.
    private static let chevron = 12.0
    private static let rise = 5.5

    /// The days on site.
    let onSite: OnSiteFigures
    /// Whether these days are open, or still go.
    let hasSign: Bool
    /// The upper edge of the row.
    let top: Double
    /// Where everything stands.
    let measures: HomeMeasures

    private var heights: Heights { measures.heights }
    private var columns: Columns { measures.columns }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            split
            Spacer(minLength: HomeDesign.Row.split)
            if let rate = onSite.rate.percent.text {
                FigureText(text: rate, number: onSite.rate.part)
                    .lettering(
                        measures.rowSize,
                        .semibold,
                        onSite.rate.percent.content == nil ? .soft : .ink,
                    )
                    .fixedSize()
            }
        }
        .stands(place(top + heights.rowText))
        if let remaining = onSite.remaining {
            Text(verbatim: remaining.text)
                .lettering(HomeDesign.Size.note, .regular, .soft)
                .minimumScaleFactor(HomeDesign.Row.least)
                .opacity(
                    measures.narrowing.rest(of: HomeDesign.Row.remainingGo)
                        * measures.strengthOfNotes
                )
                .stands(place(top + heights.rowNote))
        }
    }

    @ViewBuilder
    private var split: some View {
        if let days = onSite.split {
            let isWide = measures.width >= HomeDesign.Row.wide
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text(verbatim: (isWide ? days.text : days.shortText).text ?? "")
                    .lettering(HomeDesign.Size.small, .regular, .soft)
                    // Its room does not grow with the text.
                    .minimumScaleFactor(HomeDesign.Row.leastSplit / max(measures.text, 1))
                if hasSign {
                    Chevron(isOpen: true, rise: Self.rise * measures.text)
                        .padding(.leading, Self.chevron - Chevron.Size.half)
                        .transition(.opacity)
                }
            }
            .animation(.calm(Springs.sign), value: hasSign)
            .opacity(measures.share.part(of: HomeDesign.Row.splitComes))
        }
    }

    /// Returns a place at the right edge of the column.
    private func place(_ foot: Double) -> TextPlace {
        TextPlace(foot: foot, left: columns.share, right: columns.right, lean: .part(1))
    }
}
