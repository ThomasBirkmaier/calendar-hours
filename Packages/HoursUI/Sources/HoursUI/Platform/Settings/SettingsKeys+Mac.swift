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
        /// What the word does whose question was open last.
        @State
        private var last: Step?

        private var words: [SettingsSentence.Word] { page.sentences.flatMap(\.words) }
        /// What the word does whose question is open, or nil without one.
        private var open: Step? { words.first(where: \.isOpen)?.step }
        /// The word whose question is open or was the last one, or else the first word.
        private var word: ContentStop {
            .button((open ?? last ?? words.first?.step).map(Tap.step))
        }

        func body(content: Content) -> some View {
            content
                .modifier(KeyFocus(stop: $stop, rest: word, session: session))
                .onChange(of: open, initial: true) { last = $1 ?? last }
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
