import HoursScreen
import SwiftUI
import WidgetKit

/// The glass over the week that is read in a large widget: a matt pane that stands out of it as the
/// camera does on the back of an iPhone.
struct GlassPane: View {
    private typealias Design = PaneDesign

    /// The pixels of the screen.
    let grid: PixelGrid
    /// How round its corners are.
    var corner = LargeDesign.Glass.corner
    @Environment(\.palette)
    private var palette
    @Environment(\.colorScheme)
    private var scheme
    @Environment(\.colorSchemeContrast)
    private var contrast
    @Environment(\.widgetRenderingMode)
    private var mode

    private var form: RoundedRectangle {
        RoundedRectangle(cornerRadius: corner, style: .continuous)
    }
    private var line: Double { grid.width(LineWidth.plain) }

    var body: some View {
        if mode == .accented {
            clear
        } else {
            // One pane for each shadow, so that none of them has a shadow of its own.
            form.fill(ground.shadow(far))
            form.fill(ground.shadow(near))
            form.fill(ground.shadow(contact))
            form.fill(ground.shadow(shade).shadow(light))
            if contrast == .increased {
                form.strokeBorder(palette.color(of: .edge), lineWidth: line)
            } else {
                form.strokeBorder(edge, lineWidth: line)
            }
        }
    }

    private var ground: LinearGradient {
        LinearGradient(
            colors: [palette.color(of: Design.Pane.top), palette.color(of: Design.Pane.foot)],
            startPoint: .top,
            endPoint: .bottom,
        )
    }
    private var edge: LinearGradient {
        let middle = palette.color(of: Design.Edge.middle)
        return LinearGradient(
            colors: [palette.color(of: Design.Edge.top), middle, middle.opacity(0)],
            startPoint: .zero,
            endPoint: UnitPoint(x: 0, y: Design.Edge.end),
        )
    }

    private var light: ShadowStyle {
        .inner(
            color: .white.opacity(strength(Design.Shoulder.light)),
            radius: Design.Shoulder.radius,
            y: Design.Shoulder.lower,
        )
    }
    private var shade: ShadowStyle {
        .inner(
            color: .black.opacity(strength(Design.Shoulder.shade)),
            radius: Design.Shoulder.radius,
            y: -Design.Shoulder.lower,
        )
    }
    private var contact: ShadowStyle {
        .drop(
            color: .black.opacity(strength(Design.Contact.strength)),
            radius: Design.Contact.radius,
            y: Design.Contact.lower,
        )
    }
    private var near: ShadowStyle {
        .drop(
            color: .black.opacity(strength(Design.Near.strength)),
            radius: Design.Near.radius,
            y: Design.Near.lower,
        )
    }
    private var far: ShadowStyle {
        .drop(
            color: .black.opacity(strength(Design.Far.strength)),
            radius: Design.Far.radius,
            y: Design.Far.lower,
        )
    }

    /// The pane where the system gives the colour, so that only its strength is seen.
    @ViewBuilder
    private var clear: some View {
        let (bright, calm) = (
            Color.primary.opacity(Design.Clear.bright), Color.primary.opacity(Design.Clear.calm),
        )
        form.fill(
            LinearGradient(
                stops: [
                    stop(Design.Clear.top, at: 0),
                    stop(Design.Clear.upper, at: Design.Clear.shoulder),
                    stop(Design.Clear.lower, at: 1 - Design.Clear.shoulder),
                    stop(Design.Clear.foot, at: 1),
                ],
                startPoint: .top,
                endPoint: .bottom,
            )
        )
        form.strokeBorder(
            LinearGradient(
                colors: [bright, calm, calm, bright],
                startPoint: .topLeading,
                endPoint: .bottomTrailing,
            ),
            lineWidth: line,
        )
    }

    private func stop(_ strength: Double, at place: Double) -> Gradient.Stop {
        Gradient.Stop(color: .primary.opacity(strength), location: place)
    }

    private func strength(_ strength: Design.Strength) -> Double {
        scheme == .dark ? strength.dark : strength.light
    }
}
