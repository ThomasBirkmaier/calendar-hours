import SwiftUI

/// Fills the box of a button while a finger lies on it.
struct PressStyle: ButtonStyle {
    private static let corner = 14.0
    private static let comes = 0.05
    private static let goes = 0.35

    /// Whether everything rests.
    ///
    /// While the strip or the rows move, nothing is filled.
    @Environment(\.isAtRest)
    private var isAtRest
    @Environment(\.palette)
    private var palette

    func makeBody(configuration: Configuration) -> some View {
        let isPressed = configuration.isPressed
        return configuration.label
            .frame(maxHeight: .infinity)
            .background {
                RoundedRectangle(cornerRadius: Self.corner, style: .circular)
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
