import HoursScreen
import SwiftUI

/// The hours of a period and, on a line of its own, their target.
///
/// A unit stands behind them, unless both do not fit in one line.
struct HoursLines: View {
    /// The hours.
    let hours: HoursFigure
    /// The style of the hours.
    let style: Font.TextStyle
    /// The weight of the hours.
    let weight: Font.Weight

    var body: some View {
        if hours.target.content == nil, let unit = hours.behindActual {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: ListDesign.gap) {
                    actual
                    words(unit)
                }
                VStack(alignment: .leading, spacing: 0) {
                    actual
                    words(unit)
                }
            }
        } else {
            actual
            hours.behindActual.map(words)
        }
    }

    @ViewBuilder
    private var actual: some View {
        if let text = hours.text {
            Text(verbatim: text).listText(style, weight, hours.tone)
        }
    }

    private func words(_ content: String) -> some View {
        Text(verbatim: content).listText(.title3, .regular, .soft)
    }
}
