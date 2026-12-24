import HoursScreen
import SwiftUI

/// The days on site of a period in the list, or nothing when there is no such column.
struct RateLines: View {
    /// The words “On site”, or nil when nothing can be said about it.
    let title: String?
    /// The rate.
    let rate: RateFigure
    /// The days that it is made of, or nil.
    let split: RateSplit?
    /// The goal of a month, as a part of the bar, or nil.
    let goal: Double?
    /// The days that the goal still needs, or nil.
    let remaining: RemainingDays?
    /// The style and the weight of the rate.
    let style: Font.TextStyle
    let weight: Font.Weight
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(\.displayScale)
    private var density

    var body: some View {
        if let title {
            ListButton(spoken: rate.spoken, step: rate.step, take: take) {
                VStack(alignment: .leading, spacing: ListDesign.gap) {
                    Text(verbatim: title).listText(.subheadline, .regular, .soft)
                    if let percent = rate.percent.text {
                        Text(verbatim: percent).listText(style, weight, .ink)
                    }
                    RateBar(
                        part: rate.part,
                        goal: goal,
                        thickness: RateBar.thickness,
                        grid: PixelGrid(density: density),
                    )
                    .frame(height: ListDesign.bar)
                    if let remaining {
                        Text(verbatim: remaining.text).listText(.footnote, .regular, .soft)
                    }
                    if let text = split?.text.text {
                        Text(verbatim: text).listText(.subheadline, .regular, .soft)
                    }
                }
            }
        }
    }
}
