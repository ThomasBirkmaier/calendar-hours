import HoursScreen
import SwiftUI

/// The contour of the runner and the shadows around it.
///
/// They are drawn, because the glass of the system shows none of them on a plain ground. All of
/// this lies outside of the form.
struct RunnerShade: View {
    private static let half = 0.5

    /// Where the glass is seen.
    let box: Box
    /// How round its corners are.
    let radius: Double
    /// How far it has grown under a finger, from 0 to 1.
    let growth: Double
    /// Whether there is more than the contour.
    let hasShadows: Bool
    /// What measures the drawing, or nil.
    let meter: StripMeter?
    @Environment(\.colorScheme)
    private var scheme
    @Environment(\.displayScale)
    private var density

    var body: some View {
        MeasuredCanvas(meter: meter) { context in
            let form = RunnerForm(box: box, radius: radius, scheme: scheme)
            if hasShadows { drawShadows(of: form, in: context) }
            // One pixel, just outside of the form.
            let hair = 1 / density
            let line = form.path(grownBy: hair * Self.half)
            context.stroke(line, with: .color(form.edge(RunnerForm.contour)), lineWidth: hair)
        }
    }

    /// Draws the shadows outside of the form only.
    private func drawShadows(of form: RunnerForm, in context: GraphicsContext) {
        typealias Design = RunnerDesign
        var around = context
        around.clip(to: form.path(grownBy: 0), options: .inverse)
        var wide = around
        wide.addFilter(.blur(radius: Design.Wide.blur))
        wide.translateBy(x: 0, y: Design.Wide.lower)
        wide.fill(form.path(grownBy: -Design.Wide.smaller), with: .color(form.dark))
        var close = around
        close.addFilter(.blur(radius: Design.Close.blur))
        close.translateBy(x: 0, y: Design.Close.lower)
        close.fill(form.path(grownBy: 0), with: .color(form.edge(RunnerForm.depth)))
        guard growth > 0 else { return }
        around.addFilter(.blur(radius: Design.Lifted.blur))
        around.translateBy(x: 0, y: Design.Lifted.lower)
        around.fill(
            form.path(grownBy: -Design.Lifted.smaller),
            with: .color(form.dark.opacity(growth)),
        )
    }
}
