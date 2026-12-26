#if os(macOS)
    import HoursScreen
    import SwiftUI

    /// The keys in the window of the settings.
    ///
    /// Escape closes the open question, and without one the window.
    struct SettingsKeys: ViewModifier {
        /// What the settings say.
        let page: SettingsPage
        /// The session whose settings they are.
        let session: Session
        /// Does what a click asks for.
        let take: (Tap) -> Void
        /// Closes the window.
        let close: () -> Void
        @FocusState
        private var stop: ContentStop?

        /// The open word, or the first one while no question is open.
        private var word: ContentStop {
            let words = page.sentences.flatMap(\.words)
            let open = words.first(where: \.isOpen) ?? words.first
            return .button(open.map { .step($0.step) })
        }

        func body(content: Content) -> some View {
            content
                .modifier(KeyFocus(stop: $stop, rest: word, session: session))
                .background {
                    // It counts wherever the focus is, also when nothing has it.
                    Button("", action: goBack)
                        .keyboardShortcut(.cancelAction)
                        .buttonStyle(.plain)
                        .focusable(false)
                        .opacity(0)
                        .accessibilityHidden(true)
                }
        }

        private func goBack() {
            if let tap = page.closing { take(tap) } else { close() }
        }
    }
#endif
