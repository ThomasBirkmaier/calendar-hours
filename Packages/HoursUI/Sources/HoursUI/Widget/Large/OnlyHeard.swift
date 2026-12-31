import SwiftUI

/// A box in a widget with several elements that is only heard.
struct OnlyHeard: View {
    /// How strongly it is drawn: so faintly that nobody sees it.
    ///
    /// The system leaves out of a widget what is not drawn at all, together with its words.
    private static let unseen = 0.001

    /// What VoiceOver speaks.
    let words: String

    var body: some View {
        Rectangle()
            .fill(.primary.opacity(Self.unseen))
            .accessibilityElement()
            .accessibilityLabel(words)
    }
}
