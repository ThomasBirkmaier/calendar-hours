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
    /// This as a number, which tells the digits whether to roll up or down, or nil for a word.
    let number: Double?
    @Environment(\.rollsDigits)
    private var rollsDigits
    @Environment(\.hasCause)
    private var hasCause
    @State
    private var last = Last()

    /// Whether a figure follows a figure.
    private var staysFigure: Bool {
        Self.transition(from: last.text, to: text, number) != .opacity
    }
    private var change: Animation? {
        guard rollsDigits, hasCause == last.hasCause else { return nil }
        return staysFigure ? .smooth(duration: Self.roll) : .easeInOut(duration: Self.fade)
    }

    /// Returns how one text takes the place of another: digits roll, and all else fades.
    ///
    /// - Parameters:
    ///   - last: What stood there before.
    ///   - text: What stands there now.
    ///   - number: This as a number, also zero for a word such as “Off”, or nil.
    /// - Returns: The transition.
    static func transition(
        from last: String,
        to text: String,
        _ number: Double?,
    ) -> ContentTransition {
        guard let number, [last, text].allSatisfy({ $0.contains(where: \.isNumber) })
        else { return .opacity }
        return .numericText(value: number)
    }

    func body(content: Content) -> some View {
        content
            .contentTransition(Self.transition(from: last.text, to: text, number))
            .animation(change, value: text)
            .onChange(of: Last(text: text, hasCause: hasCause), initial: true) { last = $1 }
    }
}
