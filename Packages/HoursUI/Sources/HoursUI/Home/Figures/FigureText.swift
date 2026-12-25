import SwiftUI

/// A figure whose digits roll when it changes, or a word in its place.
struct FigureText: View {
    /// The figure.
    let text: String
    /// The figure as a number, or nil when it has none.
    let number: Double?

    var body: some View {
        Text(verbatim: text).modifier(Rolling(text: text, number: number))
    }
}
