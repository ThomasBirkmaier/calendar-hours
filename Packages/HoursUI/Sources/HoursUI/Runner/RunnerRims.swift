import HoursScreen
import SwiftUI

/// The shades at the edges inside of the runner, which make its glass look thick.
///
/// They lie above the glass of the system, because that shows its middle at its edges and hides
/// what lies below them. The sheet between the rims stays clean.
struct RunnerRims: View {
    /// Where the glass is seen.
    let box: Box
    /// How round its corners are.
    let radius: Double
    /// How wide the rims at its left and at its right edge are.
    let rim: Double
    /// How far it has grown under a finger, from 0 to 1.
    let growth: Double
    /// What measures the drawing, or nil.
    let meter: StripMeter?
    @Environment(\.colorScheme)
    private var scheme

    var body: some View {
        MeasuredCanvas(meter: meter) { context in
            let form = RunnerForm(box: box, radius: radius, scheme: scheme)
            var within = context
            within.clip(to: form.path(grownBy: 0))
            drawRims(of: form, in: within)
            if growth > 0 { drawShade(of: form, in: within) }
        }
    }

    /// Draws the rims, which are darkest at the very edge and thin out evenly.
    private func drawRims(of form: RunnerForm, in context: GraphicsContext) {
        let left = form.space.divided(atDistance: rim, from: .minXEdge).slice
        let right = form.space.divided(atDistance: rim, from: .maxXEdge).slice
        let color = form.edge(RunnerForm.depth)
        let shades = Gradient(colors: [color, color.opacity(0)])
        for (side, start, end) in [
            (left, left.minX, left.maxX), (right, right.maxX, right.minX),
        ] {
            let shading = GraphicsContext.Shading.linearGradient(
                shades,
                startPoint: CGPoint(x: start, y: side.midY),
                endPoint: CGPoint(x: end, y: side.midY),
            )
            context.fill(Path(side), with: shading)
        }
    }

    /// Draws the shade that comes under a finger, which is the shadow of all that is around.
    ///
    /// What is around goes on beyond the edge of the screen, so that the shade is the same on all
    /// sides.
    private func drawShade(of form: RunnerForm, in context: GraphicsContext) {
        var within = context
        within.addFilter(.blur(radius: RunnerDesign.Lifted.innerBlur))
        let reach = -RunnerDesign.Lifted.reachOfShade
        var around = Path(form.space.insetBy(dx: reach, dy: reach))
        around.addPath(form.path(grownBy: 0))
        within.fill(
            around,
            with: .color(form.edge(RunnerForm.depth).opacity(growth)),
            style: FillStyle(eoFill: true),
        )
    }
}
