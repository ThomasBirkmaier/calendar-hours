import HoursScreen
import SwiftUI

/// The runner over the strip: a pane, the glass, and the weeks that are read.
///
/// The pane covers the weeks, because the glass would blur them. They are drawn once more above the
/// glass, bent at its rim. A finger lights the glass up and goes on to the strip.
struct RunnerView: View {
    /// Where the runner lies.
    let runner: Runner
    /// The marks of the strip.
    let marks: [Mark]
    /// What measures the drawing, or nil.
    let meter: StripMeter?
    @Environment(\.colorScheme)
    private var scheme
    @Environment(\.colorSchemeContrast)
    private var contrast
    @Environment(\.accessibilityReduceTransparency)
    private var isOpaque

    var body: some View {
        let isGlass = Self.isGlass(isOpaque: isOpaque, contrast: contrast)
        ZStack(alignment: .topLeading) {
            RunnerPane(runner: runner, isGlass: isGlass)
            if isGlass { RunnerGlass(runner: runner) }
            MeasuredCanvas(meter: meter) { context in
                RunnerPainter(runner: runner, palette: TonePalette(scheme), isBent: isGlass)
                    .paint(marks, in: context)
            }
            if !isGlass { RunnerBorder(runner: runner) }
        }
        .accessibilityHidden(true)
    }

    /// Returns whether the runner is of glass, which either of the two settings rules out.
    static func isGlass(isOpaque: Bool, contrast: ColorSchemeContrast) -> Bool {
        !isOpaque && contrast == .standard
    }
}
