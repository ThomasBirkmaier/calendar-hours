import HoursScreen
import SwiftUI

/// The hours of a month or a year with what stands behind them, as one text.
///
/// So both have the same size when they get smaller in order to fit.
struct HoursText: View {
    /// The hours.
    let hours: HoursFigure
    /// Their size, in points.
    let size: Double
    @Environment(\.palette)
    private var palette
    @Environment(\.textScale)
    private var scale

    var body: some View {
        let actual = hours.text ?? ""
        let target = hours.behindActual.map { " " + $0 } ?? ""
        Text(run(actual, .semibold, hours.tone) + run(target, .regular, .soft))
            .lineLimit(1)
            .modifier(Rolling(text: actual + target, number: hours.actualNumber))
    }

    /// Returns a part of the text in its weight and tone.
    private func run(_ words: String, _ weight: Font.Weight, _ tone: Tone) -> AttributedString {
        var run = AttributedString(words)
        run.swiftUI.font = .system(size: size, weight: weight).monospacedDigit()
        run.swiftUI.tracking = Lettering.mark(of: scale)
        run.swiftUI.foregroundColor = palette.color(of: tone)
        return run
    }
}
