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
    @Environment(\.colorScheme)
    private var scheme
    @Environment(\.colorSchemeContrast)
    private var contrast
    @Environment(\.accessibilityReduceTransparency)
    private var isOpaque

    var body: some View {
        let isGlass = !isOpaque && contrast == .standard
        ZStack(alignment: .topLeading) {
            RunnerPane(runner: runner, isGlass: isGlass)
            if isGlass { RunnerGlass(runner: runner) }
            Canvas { context, _ in
                let palette = TonePalette(scheme)
                RunnerPainter(runner: runner, palette: palette, isBent: isGlass)
                    .paint(marks, in: context)
            }
        }
        .accessibilityHidden(true)
    }
}
