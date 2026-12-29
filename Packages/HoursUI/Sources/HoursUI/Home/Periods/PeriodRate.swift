import HoursCore
import HoursScreen
import SwiftUI

/// The days on site of a month or a year in words: the rate, the days that it is made of, and those
/// that a month still needs.
struct PeriodRate: View {
    /// From the rate to the middle of the sign before it, and how far this stands above the foot,
    /// as a part of the size of the rate.
    private static let chevron = 12.0
    private static let rise = 0.33

    /// The days on site.
    let onSite: OnSiteFigures
    /// The length of the period.
    let unit: Period.Unit
    /// The form of the days that a month still needs for which there is room, or nil when it needs
    /// none.
    let remaining: String?
    /// Whether these days are open, or still go.
    let hasSign: Bool
    /// Where it stands.
    let place: PeriodPlace
    /// Where everything stands.
    let measures: HomeMeasures
    @Environment(\.light)
    private var light

    private var columns: Columns { place.columns }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            if place.space.split > 0 { split }
            Spacer(minLength: HomeDesign.Row.split)
            if let rate = onSite.rate.percent.text {
                if place.space.choosesForms {
                    Chevron(isOpen: true, rise: place.heights.shareSize * Self.rise)
                        .padding(.trailing, Self.chevron - Chevron.Size.half)
                        .opacity(place.space.sign)
                }
                FigureText(text: rate, number: onSite.rate.part)
                    .lettering(
                        place.size(of: \.shareSize),
                        .semibold,
                        onSite.rate.percent.content == nil ? .soft : .ink,
                    )
                    .fixedSize()
            }
        }
        .opacity(light[unit.litRate])
        .stands(end(above: \.figure))
        if let remaining {
            Text(verbatim: remaining)
                .lettering(HomeDesign.Size.note, .regular, .soft)
                .minimumScaleFactor(measures.least(HomeDesign.Row.least))
                .opacity(
                    measures.narrowing.rest(of: HomeDesign.Row.remainingGo)
                        * measures.strengthOfPeriodNotes * measures.heights.notes
                        * light[.goal]
                )
                .stands(end(above: \.note))
        }
    }

    @ViewBuilder
    private var split: some View {
        if let days = onSite.split {
            let isWide = measures.width >= HomeDesign.Row.wide
            SplitText(text: (isWide ? days.text : days.shortText).text ?? "", hasSign: hasSign)
                .minimumScaleFactor(measures.least(HomeDesign.Row.leastSplit))
                .opacity(measures.share.part(of: HomeDesign.Row.splitComes) * place.space.split)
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
