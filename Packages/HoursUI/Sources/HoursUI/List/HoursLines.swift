import HoursScreen
import SwiftUI

/// The hours of a period and, on a line of its own, what stands behind them.
struct HoursLines: View {
    /// The hours.
    let hours: HoursFigure
    /// The style of the hours.
    let style: Font.TextStyle
    /// The weight of the hours.
    let weight: Font.Weight

    var body: some View {
        if let actual = hours.actual.text {
            Text(verbatim: actual).listText(style, weight, .ink)
        }
        if let target = hours.behindActual {
            Text(verbatim: target).listText(.title3, .regular, .soft)
        }
    }
}
