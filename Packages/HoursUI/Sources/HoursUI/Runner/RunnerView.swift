import HoursScreen
import SwiftUI

/// The runner over the strip: the light around it, the glass, and the weeks that are read.
///
/// The strip itself has a sheet there that covers it. Whoever wants less transparency or more
/// contrast sees this sheet with a border and no glass. Behind other windows, only the contour of
/// the sheet is left.
struct RunnerView: View {
    /// The glass and all that is seen in it.
    let runner: Runner
    /// The colours.
    let palette: TonePalette
    /// Whether there is glass.
    let isGlass: Bool
    /// What measures the drawing, or nil.
    let meter: StripMeter?
    @Environment(\.isInFront)
    private var isInFront

    var body: some View {
        ZStack(alignment: .topLeading) {
            if isGlass {
                RunnerShade(
                    box: runner.box,
                    radius: runner.radius,
                    growth: runner.growth,
                    hasShadows: isInFront,
                    meter: meter,
                )
                if isInFront {
                    RunnerGlass(box: runner.rest, radius: runner.radius)
                    RunnerRims(
                        box: runner.box,
                        radius: runner.radius,
                        rim: runner.rim,
                        growth: runner.growth,
                        meter: meter,
                    )
                }
            }
            MeasuredCanvas(meter: meter) { context in
                RunnerPainter(palette: palette, isGlass: isGlass).paint(runner, in: context)
            }
        }
        .modifier(GlassRing(runner: runner))
    }

    /// Returns whether the runner is of glass, which each of the two settings rules out.
    static func isGlass(reducesTransparency: Bool, contrast: ColorSchemeContrast) -> Bool {
        !reducesTransparency && contrast == .standard
    }
}
