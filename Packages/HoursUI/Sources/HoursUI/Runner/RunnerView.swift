import HoursScreen
import SwiftUI

/// The runner over the strip: the light around it, the glass, and the weeks that are read.
///
/// The strip itself has a sheet there that covers it. Whoever wants less transparency or more
/// contrast sees this sheet with a border and no glass.
struct RunnerView: View {
    /// The glass and all that is seen in it.
    let runner: Runner
    /// The names of months that the glass would cover.
    let names: [Mark]
    /// The colours.
    let palette: TonePalette
    /// Whether there is glass.
    let isGlass: Bool
    /// What measures the drawing, or nil.
    let meter: StripMeter?

    var body: some View {
        ZStack(alignment: .topLeading) {
            if isGlass {
                RunnerShade(
                    box: runner.box,
                    rest: runner.rest,
                    radius: runner.radius,
                    meter: meter,
                )
                RunnerGlass(box: runner.rest, radius: runner.radius)
            }
            MeasuredCanvas(meter: meter) { context in
                RunnerPainter(palette: palette, isGlass: isGlass).paint(runner, names, in: context)
            }
        }
    }

    /// Returns whether the runner is of glass, which each of the two settings rules out.
    static func isGlass(reducesTransparency: Bool, contrast: ColorSchemeContrast) -> Bool {
        !reducesTransparency && contrast == .standard
    }
}
