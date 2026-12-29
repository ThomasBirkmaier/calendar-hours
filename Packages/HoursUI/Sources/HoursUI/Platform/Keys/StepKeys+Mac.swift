#if os(macOS)
    import AppKit
    import HoursScreen
    import SwiftUI

    /// The keys that move the weeks wherever the focus is in the content.
    ///
    /// The menu has the ones with the Command key.
    struct StepKeys: ViewModifier {
        /// The session that takes the steps.
        let session: Session
        @FocusState
        private var stop: ContentStop?

        func body(content: Content) -> some View {
            content
                .overlay { DayStop(session: session) }
                .modifier(
                    KeyFocus(stop: $stop, session: session) {
                        NSApplication.shared.isFullKeyboardAccessEnabled
                    }
                )
                .onKeyPress(keys: ContentKey.all, phases: [.down, .repeat]) { press in
                    guard press.modifiers.isDisjoint(with: ContentKey.others),
                        let key = ContentKey(press.key),
                        key.counts(at: stop, inSettings: session.screen.place.isInSettings)
                    else { return .ignored }
                    session.press(key)
                    return .handled
                }
                .onExitCommand { session.take(.back) }
        }
    }
#endif
