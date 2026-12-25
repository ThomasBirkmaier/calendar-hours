import HoursScreen
import SwiftUI

/// The form of the runner and the black or white that light leaves at its edge.
struct RunnerForm {
    /// How much of black or white is seen on a light and on a dark ground.
    typealias Strength = (light: Double, dark: Double)

    static let contour: Strength = (0.2, 0.12)
    static let shadow: Strength = (0.16, 0.35)
    static let depth: Strength = (0.09, 0.09)
    private static let half = 0.5

    /// Where the glass is seen.
    let box: Box
    /// How round its corners are.
    let radius: Double
    /// Whether the ground is light or dark.
    let scheme: ColorScheme

    var space: CGRect { CGRect(box) }
    /// The black of the wide shadows, which is black on a dark ground too.
    var dark: Color {
        .black.opacity(scheme == .dark ? Self.shadow.dark : Self.shadow.light)
    }

    /// Returns black on a light ground and white on a dark one.
    func edge(_ strength: Strength) -> Color {
        scheme == .dark ? .white.opacity(strength.dark) : .black.opacity(strength.light)
    }

    /// Returns the form of the glass, larger or smaller by the same length on each side.
    ///
    /// A form that is narrower than what is taken away has no width.
    func path(grownBy length: Double) -> Path {
        let least = -min(space.width, space.height) * Self.half
        let grown = max(length, least)
        return RoundedRectangle(cornerRadius: max(radius + grown, 0), style: .circular)
            .path(in: space.insetBy(dx: -grown, dy: -grown))
    }
}
