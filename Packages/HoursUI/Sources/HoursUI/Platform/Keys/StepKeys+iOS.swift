#if os(iOS)
    import HoursScreen
    import SwiftUI

    /// The keys that move the weeks wherever the focus is.
    ///
    /// They belong to buttons that nobody sees. The menu has the ones with the Command key.
    struct StepKeys: ViewModifier {
        private static let steps: [(key: KeyEquivalent, step: Step)] = [
            (.leftArrow, .move(-1)), (.rightArrow, .move(1)), (.home, .today), (.escape, .back),
        ]

        /// The session that takes the steps.
        let session: Session

        private var buttons: some View {
            ZStack {
                ForEach(Self.steps, id: \.step) { shortcut in
                    Button("") { session.take(shortcut.step) }
                        .keyboardShortcut(shortcut.key, modifiers: [])
                        .focusable(false)
                }
            }
            .buttonStyle(.plain)
            .opacity(0)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }

        func body(content: Content) -> some View {
            content.background { buttons }
        }
    }
#endif
