import SwiftUI

/// Fills the box of a button while a finger or a pointer lies on it, and makes all of the box take
/// both.
struct PressFill: ViewModifier {
    /// The radius of the corners.
    static let corner = 14.0
    /// The box itself.
    static var form: RoundedRectangle { RoundedRectangle(cornerRadius: corner, style: .circular) }

    private static let comes = 0.05
    private static let goes = 0.35
    /// How long it takes when only a pointer comes over the box or leaves it.
    private static let passes = 0.24

    /// Whether a finger lies on the button.
    let isPressed: Bool
    /// Whether everything rests.
    ///
    /// While the strip or the rows move, nothing is filled.
    @Environment(\.isAtRest)
    private var isAtRest
    @Environment(\.palette)
    private var palette
    @State
    private var hasPointer = false

    func body(content: Content) -> some View {
        content
            .background {
                Self.form
                    .fill(palette.press)
                    .opacity((isPressed || hasPointer) && isAtRest ? 1 : 0)
                    .animation(
                        .easeOut(duration: isPressed ? Self.comes : Self.goes),
                        value: isPressed,
                    )
            }
            .contentShape(.rect)
            .onHover { isOver in
                withAnimation(.easeOut(duration: Self.passes)) { hasPointer = isOver }
            }
    }
}
