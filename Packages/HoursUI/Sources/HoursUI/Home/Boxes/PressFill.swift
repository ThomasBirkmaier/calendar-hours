import SwiftUI

/// Fills the box of a button while a finger lies on it, and makes all of the box take the finger.
struct PressFill: ViewModifier {
    /// The radius of the corners.
    static let corner = 14.0
    /// The box itself.
    static var form: RoundedRectangle { RoundedRectangle(cornerRadius: corner, style: .circular) }

    private static let comes = 0.05
    private static let goes = 0.35

    /// Whether a finger lies on the button.
    let isPressed: Bool
    /// Whether everything rests.
    ///
    /// While the strip or the rows move, nothing is filled.
    @Environment(\.isAtRest)
    private var isAtRest
    @Environment(\.palette)
    private var palette

    func body(content: Content) -> some View {
        content
            .background {
                Self.form
                    .fill(palette.press)
                    .opacity(isPressed && isAtRest ? 1 : 0)
                    .animation(
                        .easeOut(duration: isPressed ? Self.comes : Self.goes),
                        value: isPressed,
                    )
            }
            .contentShape(.rect)
    }
}
