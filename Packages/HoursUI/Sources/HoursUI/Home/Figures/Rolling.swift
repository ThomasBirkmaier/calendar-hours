import SwiftUI

/// Lets the digits of a figure roll when it changes.
///
/// While the strip runs, the figure switches at once. So it does when a cause comes, because a
/// figure that is no longer true must not roll down to nothing.
struct Rolling: ViewModifier {
    /// What stood there before.
    private struct Last: Equatable {
        var text = ""
        var hasCause = false
    }

    /// How long the digits take, and how long a word takes to give way to a figure.
    private static let roll = 0.42
    private static let fade = 0.26

    /// What stands there now.
    let text: String
    @Environment(\.rollsDigits)
    private var rollsDigits
    @Environment(\.hasCause)
    private var hasCause
    @State
    private var last = Last()

    /// Whether a figure follows a figure.
    private var staysFigure: Bool {
        text.contains(where: \.isNumber) && last.text.contains(where: \.isNumber)
    }
    private var change: Animation? {
        guard rollsDigits, hasCause == last.hasCause else { return nil }
        return staysFigure ? .smooth(duration: Self.roll) : .easeInOut(duration: Self.fade)
    }

    func body(content: Content) -> some View {
        content
            .contentTransition(staysFigure ? .numericText() : .opacity)
            .animation(change, value: text)
            .onChange(of: Last(text: text, hasCause: hasCause), initial: true) { last = $1 }
    }
}
