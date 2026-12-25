import HoursScreen
import SwiftUI

/// The keys that move the weeks wherever the focus is.
///
/// They belong to buttons that nobody sees. The menu has the ones with the Command key.
struct StepKeys: View {
    private static let steps: [(key: KeyEquivalent, step: Step)] = [
        (.leftArrow, .move(-1)), (.rightArrow, .move(1)), (.home, .today), (.escape, .back),
    ]

    /// Does what a key asks for.
    let take: (Step) -> Void

    var body: some View {
        ZStack {
            ForEach(Self.steps, id: \.step) { shortcut in
                Button("") { take(shortcut.step) }
                    .keyboardShortcut(shortcut.key, modifiers: [])
                    .focusable(false)
            }
        }
        .buttonStyle(.plain)
        .opacity(0)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
