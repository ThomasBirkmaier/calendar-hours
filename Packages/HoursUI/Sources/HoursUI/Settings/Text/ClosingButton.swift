import HoursScreen
import SwiftUI

/// Closes the open question of the settings by a tap beside its choices.
struct ClosingButton: View {
    /// What the settings say.
    let page: SettingsPage
    /// Does what a tap asks for.
    let take: (Tap) -> Void

    var body: some View {
        if let tap = page.closing {
            Button {
                take(tap)
            } label: {
                Color.clear.contentShape(.rect)
            }
            .buttonStyle(.plain)
            // Escape does the same.
            .focusable(false)
            // The word itself says that it closes the question.
            .accessibilityHidden(true)
        }
    }
}
