#if os(macOS)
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
        @State
        private var sight = KeySight()

        func body(content: Content) -> some View {
            content
                .overlay { DayStop(session: session) }
                .environment(\.contentStop, $stop)
                .environment(\.showsFocus, sight.isByKeys)
                .onAppear { sight.watch() }
                .onDisappear { sight.end() }
                .modifier(FocusKeeper(stop: $stop, session: session))
                .onKeyPress(keys: ContentKey.all, phases: [.down, .repeat]) { press in
                    guard press.modifiers.isDisjoint(with: ContentKey.others),
                        let key = ContentKey(press.key), key.counts(at: stop)
                    else { return .ignored }
                    session.press(key)
                    return .handled
                }
                .onExitCommand { session.take(.back) }
        }
    }
#endif
