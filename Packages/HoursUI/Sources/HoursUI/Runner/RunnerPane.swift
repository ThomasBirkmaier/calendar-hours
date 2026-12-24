import HoursScreen
import SwiftUI

/// What lies under the glass of the runner: a plain ground, its contour and its shadow.
///
/// The glass of the system has no shadow of its own and is hardly seen on a light ground.
struct RunnerPane: View {
    /// How much of a colour is seen on a light and on a dark ground.
    private typealias Strength = (light: Double, dark: Double)

    /// How bright the ground is in the dark.
    ///
    /// Below glass it is black, because the glass adds light of its own.
    private static let darkGround = 0.07
    private static let contour: Strength = (0.2, 0.12)
    /// Half of the contour lies below the glass.
    private static let contourWidth = 0.67
    private static let border = 1.0
    private static let shadow: Strength = (0.16, 0.35)
    private static let shadowRadius = 9.0
    private static let shadowDrop = 4.0

    /// Where the runner lies.
    let runner: Runner
    /// Whether glass lies above.
    let isGlass: Bool
    @Environment(\.colorScheme)
    private var scheme

    private var isDark: Bool { scheme == .dark }
    private var ground: Color {
        guard isDark else { return .white }
        return isGlass ? .black : Color(white: Self.darkGround)
    }

    var body: some View {
        Canvas { context, _ in
            if isGlass { castShadow(in: context) }
            context.fill(runner.shape, with: .color(ground))
            if isGlass { drawContour(in: context) } else { drawBorder(in: context) }
        }
    }

    private func drawContour(in context: GraphicsContext) {
        let line: Color =
            isDark ? .white.opacity(Self.contour.dark) : .black.opacity(Self.contour.light)
        context.stroke(runner.shape, with: .color(line), lineWidth: Self.contourWidth)
    }

    /// Draws the border that says where the runner lies when there is no glass.
    private func drawBorder(in context: GraphicsContext) {
        // It is twice as wide, because the half outside of the shape is cut off.
        var inside = context
        inside.clip(to: runner.shape)
        let color = TonePalette(scheme).color(of: .soft)
        inside.stroke(runner.shape, with: .color(color), lineWidth: Self.border + Self.border)
    }

    /// Draws the shadow around the shape and nothing below it.
    private func castShadow(in context: GraphicsContext) {
        let strength = isDark ? Self.shadow.dark : Self.shadow.light
        var around = context
        around.clip(to: runner.shape, options: .inverse)
        around.addFilter(
            .shadow(
                color: .black.opacity(strength),
                radius: Self.shadowRadius,
                y: Self.shadowDrop,
            )
        )
        around.fill(runner.shape, with: .color(.black))
    }
}
