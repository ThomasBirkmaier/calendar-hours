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
    /// Where it stands.
    let place: PeriodPlace
    /// Where everything stands.
    let measures: HomeMeasures

    private var columns: Columns { place.columns }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            split
            Spacer(minLength: HomeDesign.Row.split)
            if let rate = onSite.rate.percent.text {
                FigureText(text: rate, number: onSite.rate.part)
                    .lettering(
                        place.size(of: \.shareSize),
                        .semibold,
                        onSite.rate.percent.content == nil ? .soft : .ink,
                    )
                    .fixedSize()
            }
        }
        .stands(end(above: \.figure))
        if let remaining = onSite.remaining {
            Text(verbatim: remaining.text)
                .lettering(HomeDesign.Size.note, .regular, .soft)
                .minimumScaleFactor(measures.least(HomeDesign.Row.least))
                .opacity(
                    measures.narrowing.rest(of: HomeDesign.Row.remainingGo)
                        * measures.strengthOfNotes
                )
                .stands(end(above: \.note))
        }
    }

    @ViewBuilder
    private var split: some View {
        if let days = onSite.split {
            let isWide = measures.width >= HomeDesign.Row.wide
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text(verbatim: (isWide ? days.text : days.shortText).text ?? "")
                    .lettering(HomeDesign.Size.small, .regular, .soft)
                    .minimumScaleFactor(measures.least(HomeDesign.Row.leastSplit))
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

    /// Returns the end of a line at the right edge of the days on site.
    private func end(above foot: KeyPath<RowHeights, Double>) -> TextPlace {
        TextPlace(
            foot: place.height(of: foot),
            left: columns.share,
            right: columns.shareEnd,
            lean: .part(1),
        )
    }
}
