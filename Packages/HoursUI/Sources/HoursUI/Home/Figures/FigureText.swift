import SwiftUI

/// A figure whose digits roll when it changes while everything rests.
///
/// While the strip runs, it switches at once.
struct FigureText: View {
    private static let roll = 0.42

    /// The figure.
    let text: String
    @Environment(\.isAtRest)
    private var isAtRest

    var body: some View {
        Text(verbatim: text)
            .contentTransition(.numericText())
            .animation(isAtRest ? .smooth(duration: Self.roll) : nil, value: text)
    }
}
