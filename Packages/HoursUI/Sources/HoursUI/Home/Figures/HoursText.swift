import HoursScreen
import SwiftUI

/// The hours of a month or a year with what stands behind them, as one text.
///
/// So both get smaller together in order to fit.
struct HoursText: View {
    /// How much more the hours count than the target for the way in which the digits roll.
    private static let weight = 1_000_000.0

    /// The hours.
    let hours: HoursFigure
    /// Their size, in points.
    let size: Double
    /// The size of the target behind them.
    let targetSize: Double
    @Environment(\.palette)
    private var palette
    @Environment(\.textScale)
    private var scale
    @Environment(\.light)
    private var light

    /// Grows with the hours, and with the target as long as the hours stay as they are.
    ///
    /// Both are one text, and its digits roll in one direction.
    var number: Double? {
        hours.actualNumber.map { $0 * Self.weight + (hours.targetNumber ?? 0) }
    }

    var body: some View {
        let actual = hours.text ?? ""
        let target = hours.behindActual.map { " " + $0 } ?? ""
        Text(
            run(actual, size, .semibold, hours.tone, .hours)
                + run(target, targetSize, .regular, .soft, .target)
        )
        .lineLimit(1)
        .modifier(Rolling(text: actual + target, number: number))
    }

    /// Returns a part of the text in its weight, its tone and its light.
    private func run(
        _ words: String,
        _ size: Double,
        _ weight: Font.Weight,
        _ tone: Tone,
        _ part: Light.Part,
    ) -> AttributedString {
        var run = AttributedString(words)
        run.swiftUI.font = .system(size: size, weight: weight).monospacedDigit()
        run.swiftUI.tracking = Lettering.mark(of: scale)
        run.swiftUI.foregroundColor = palette.color(of: tone).opacity(light[part])
        return run
    }
}

extension HoursText {
    /// Creates hours with a target of the same size.
    init(hours: HoursFigure, size: Double) {
        self.init(hours: hours, size: size, targetSize: size)
    }
}
