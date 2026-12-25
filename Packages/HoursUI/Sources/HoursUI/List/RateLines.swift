import HoursScreen
import SwiftUI

/// The days on site of a period in the list, or nothing when there is no such column.
struct RateLines: View {
    /// The words “On site”, or nil when there is nothing below them.
    let title: String?
    /// The days on site, or nil when the person does not use them.
    let onSite: OnSiteFigures?
    /// The style and the weight of the rate.
    let style: Font.TextStyle
    let weight: Font.Weight
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(\.displayScale)
    private var density

    var body: some View {
        if let title, let onSite {
            let rate = onSite.rate
            ListButton(
                spoken: rate.spoken,
                state: .of(isOpen: rate.isOpen),
                step: rate.step,
                take: take,
            ) {
                VStack(alignment: .leading, spacing: ListDesign.gap) {
                    Text(verbatim: title).listText(.subheadline, .regular, .soft)
                    if let percent = rate.percent.text {
                        Text(verbatim: percent)
                            .listText(style, weight, rate.percent.content == nil ? .soft : .ink)
                    }
                    RateBar(
                        part: rate.part,
                        goal: onSite.goal,
                        thickness: RateBar.thickness,
                        grid: PixelGrid(density: density),
                    )
                    .frame(height: ListDesign.bar)
                    if let remaining = onSite.remaining {
                        Text(verbatim: remaining.text).listText(.footnote, .regular, .soft)
                    }
                    if let text = onSite.split?.text.text {
                        Text(verbatim: text).listText(.subheadline, .regular, .soft)
                    }
                }
            }
        }
    }
}
