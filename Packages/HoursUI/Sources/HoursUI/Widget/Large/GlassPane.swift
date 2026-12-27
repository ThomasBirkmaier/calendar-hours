import HoursScreen
import SwiftUI
import WidgetKit

/// The glass over the week that is read: a pane that lies on the widget and catches the light.
struct GlassPane: View {
    /// How strong black or white is on a light and on a dark background.
    private typealias Strength = (light: Double, dark: Double)

    /// Below the pane: how wide its shadows are, and how far down they lie.
    private enum Shadow {
        static let wide = 9.0
        static let lower = 5.0
        static let close = 1.0
    }

    /// The greys at the top and at the foot of the pane.
    private static let top: TonePalette.Grey = (0xFF, 0x2E)
    private static let foot: TonePalette.Grey = (0xF6, 0x1D)
    /// The edge where it faces the light, and between these two corners.
    private static let bright: Strength = (0.1, 0.55)
    private static let calm: Strength = (0.2, 0.14)
    /// The wide shadow below the pane and the close one around it.
    private static let wide: Strength = (0.13, 0.5)
    private static let close: Strength = (0.1, 0.3)
    /// The light inside the edge, which only a light pane needs.
    private static let inner: Strength = (1, 0)
    /// The pane and its edge where the system gives the colour.
    private static let clear = 0.08
    private static let clearBright = 0.6
    private static let clearCalm = 0.18

    /// The pixels of the screen.
    let grid: PixelGrid
    @Environment(\.palette)
    private var palette
    @Environment(\.colorScheme)
    private var scheme
    @Environment(\.colorSchemeContrast)
    private var contrast
    @Environment(\.widgetRenderingMode)
    private var mode

    private var form: RoundedRectangle {
        RoundedRectangle(cornerRadius: LargeDesign.Glass.corner, style: .continuous)
    }

    var body: some View {
        if mode == .accented {
            form.fill(.primary.opacity(Self.clear))
            edge(.primary.opacity(Self.clearBright), .primary.opacity(Self.clearCalm))
        } else {
            form.fill(ground)
                .shadow(
                    color: .black.opacity(strength(Self.wide)),
                    radius: Shadow.wide,
                    y: Shadow.lower,
                )
                .shadow(
                    color: .black.opacity(strength(Self.close)),
                    radius: Shadow.close,
                    y: Shadow.close,
                )
            if contrast == .increased {
                form.strokeBorder(palette.color(of: .edge), lineWidth: grid.width(LineWidth.plain))
            } else {
                form.inset(by: line)
                    .strokeBorder(.white.opacity(strength(Self.inner)), lineWidth: line)
                edge(light(Self.bright), light(Self.calm))
            }
        }
    }

    private var line: Double { grid.width(LineWidth.fine) }
    private var ground: LinearGradient {
        LinearGradient(
            colors: [palette.color(of: Self.top), palette.color(of: Self.foot)],
            startPoint: .top,
            endPoint: .bottom,
        )
    }

    /// Returns the edge, which is bright at the corner that faces the light and at the opposite
    /// one, where the light leaves the glass.
    private func edge(_ bright: Color, _ calm: Color) -> some View {
        form.strokeBorder(
            LinearGradient(
                colors: [bright, calm, calm, bright],
                startPoint: .topLeading,
                endPoint: .bottomTrailing,
            ),
            lineWidth: line,
        )
    }

    private func light(_ strength: Strength) -> Color {
        scheme == .dark ? .white.opacity(strength.dark) : .black.opacity(strength.light)
    }

    private func strength(_ strength: Strength) -> Double {
        scheme == .dark ? strength.dark : strength.light
    }
}
