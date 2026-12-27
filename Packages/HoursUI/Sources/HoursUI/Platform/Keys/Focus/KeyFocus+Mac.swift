#if os(macOS)
    import SwiftUI

    /// Lets the views in a window hand on the focus and see whether the person goes by keys.
    struct KeyFocus: ViewModifier {
        /// What has the focus.
        let stop: FocusState<ContentStop?>.Binding
        /// What gets it when none of the heirs of the last one is there.
        let rest: ContentStop
        /// The session that is seen.
        let session: Session
        @State
        private var sight = KeySight()

        func body(content: Content) -> some View {
            content
                .environment(\.contentStop, stop)
                .environment(\.showsFocus, sight.isByKeys)
                .onAppear { sight.watch() }
                .onDisappear { sight.end() }
                .modifier(FocusKeeper(stop: stop, rest: rest, session: session))
        }
    }
#endif
