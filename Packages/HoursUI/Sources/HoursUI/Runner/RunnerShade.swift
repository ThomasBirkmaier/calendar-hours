import HoursScreen
import SwiftUI

/// The contour, the shadows and the rims of the runner.
///
/// They are drawn, because the glass of the system shows none of them on a plain ground. The sheet
/// below the glass stays clean between its rims, except for a shade at its edge while the glass has
/// grown under a finger.
struct RunnerShade: View {
    /// How much of black or white is seen on a light and on a dark ground.
    private typealias Strength = (light: Double, dark: Double)

    private static let contour: Strength = (0.2, 0.12)
    private static let shadow: Strength = (0.16, 0.35)
    private static let depth: Strength = (0.09, 0.09)
    private static let half = 0.5

    /// Where the glass is seen.
    let box: Box
    /// How round its corners are.
    let radius: Double
    /// How wide the rims at its left and at its right edge are.
    let rim: Double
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

    private var space: CGRect { CGRect(box) }
    private var form: Path { form(grownBy: 0) }
    private var dark: Color {
        .black.opacity(scheme == .dark ? Self.shadow.dark : Self.shadow.light)
    }

    var body: some View {
        MeasuredCanvas(meter: meter) { context in
            if hasShadows {
                drawShadows(in: context)
                drawRims(in: context)
                if growth > 0 { drawShade(in: context) }
            }
            // One pixel, just outside of the form.
            let hair = 1 / density
            let line = form(grownBy: hair * Self.half)
            context.stroke(line, with: .color(edge(Self.contour)), lineWidth: hair)
        }
    }

    /// Draws the shadows outside of the form only.
    private func drawShadows(in context: GraphicsContext) {
        typealias Design = RunnerDesign
        var around = context
        around.clip(to: form, options: .inverse)
        var wide = around
        wide.addFilter(.blur(radius: Design.Wide.blur))
        wide.translateBy(x: 0, y: Design.Wide.lower)
        wide.fill(form(grownBy: -Design.Wide.smaller), with: .color(dark))
        var close = around
        close.addFilter(.blur(radius: Design.Close.blur))
        close.translateBy(x: 0, y: Design.Close.lower)
        close.fill(form, with: .color(edge(Self.depth)))
        guard growth > 0 else { return }
        around.addFilter(.blur(radius: Design.Lifted.blur))
        around.translateBy(x: 0, y: Design.Lifted.lower)
        around.fill(
            form(grownBy: -Design.Lifted.smaller),
            with: .color(dark.opacity(growth)),
        )
    }

    /// Draws the rims, which are darkest at the very edge and thin out evenly, so that the glass
    /// looks thick.
    private func drawRims(in context: GraphicsContext) {
        var within = context
        within.clip(to: form)
        let left = space.divided(atDistance: rim, from: .minXEdge).slice
        let right = space.divided(atDistance: rim, from: .maxXEdge).slice
        let color = edge(Self.depth)
        let shades = Gradient(colors: [color, color.opacity(0)])
        for (side, start, end) in [
            (left, left.minX, left.maxX), (right, right.maxX, right.minX),
        ] {
            let shading = GraphicsContext.Shading.linearGradient(
                shades,
                startPoint: CGPoint(x: start, y: side.midY),
                endPoint: CGPoint(x: end, y: side.midY),
            )
            within.fill(Path(side), with: shading)
        }
    }

    /// Draws the shade at the edge inside of the form, which is the shadow of all that is around.
    ///
    /// What is around goes on beyond the edge of the screen, so that the shade is the same on all
    /// sides.
    private func drawShade(in context: GraphicsContext) {
        var within = context
        within.clip(to: form)
        within.addFilter(.blur(radius: RunnerDesign.Lifted.innerBlur))
        let reach = -RunnerDesign.Lifted.reachOfShade
        var around = Path(space.insetBy(dx: reach, dy: reach))
        around.addPath(form)
        within.fill(
            around,
            with: .color(edge(Self.depth).opacity(growth)),
            style: FillStyle(eoFill: true),
        )
    }

    /// Returns black on a light ground and white on a dark one.
    private func edge(_ strength: Strength) -> Color {
        scheme == .dark ? .white.opacity(strength.dark) : .black.opacity(strength.light)
    }

    /// Returns the form of the glass, larger or smaller by the same length on each side.
    ///
    /// A form that is narrower than what is taken away has no width.
    private func form(grownBy length: Double) -> Path {
        let least = -min(space.width, space.height) * Self.half
        let grown = max(length, least)
        return RoundedRectangle(cornerRadius: max(radius + grown, 0), style: .circular)
            .path(in: space.insetBy(dx: -grown, dy: -grown))
    }
}
