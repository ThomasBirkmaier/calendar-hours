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
        /// The keys that need the strip, which the list for large text does not have.
        private static let keys: [KeyEquivalent] = [.pageUp, .pageDown, .upArrow, .downArrow]

        /// The session that takes the steps.
        let session: Session

        private var buttons: some View {
            ZStack {
                ForEach(Self.steps, id: \.step) { shortcut in
                    button(shortcut.key) { session.take(shortcut.step) }
                }
                if session.screen.room.fits {
                    ForEach(Self.keys, id: \.self) { key in
                        button(key) {
                            if let way = ContentKey(key) { session.press(way) }
                        }
                    }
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

        private func button(_ key: KeyEquivalent, act: @escaping () -> Void) -> some View {
            Button("", action: act)
                .keyboardShortcut(key, modifiers: [])
                .focusable(false)
        }
    }
#endif
