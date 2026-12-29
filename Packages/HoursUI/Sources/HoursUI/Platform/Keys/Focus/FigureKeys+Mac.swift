#if os(macOS)
    import SwiftUI

    /// Makes a button of the content a stop of the Tab key, where Space and Return do what a click
    /// does.
    struct FigureKeys: ViewModifier {
        /// Which stop it is.
        let stop: ContentStop
        /// Whether the button is there to be used, and not only on its way out.
        let isSeen: Bool
        /// Does what a click does.
        let act: () -> Void
        @Environment(\.contentStop)
        private var focus

        func body(content: Content) -> some View {
            content
                .modifier(LeftOut(key: "inner"))
                .focusable(isSeen, interactions: .activate)
                .stands(for: stop, in: focus)
                .preference(key: TabStops.self, value: isSeen ? [stop] : [])
                .modifier(FocusRing(stop: stop, form: PressFill.form))
                .onChange(of: stop) { last, next in
                    // It is the same button, but the click now asks for something else.
                    if let focus, focus.wrappedValue == last { focus.wrappedValue = next }
                }
                // Further inside, it would not be asked.
                .onKeyPress(keys: [.space, .return], phases: .down) { press in
                    guard press.modifiers.isDisjoint(with: ContentKey.others) else {
                        return .ignored
                    }
                    act()
                    return .handled
                }
        }
    }
#endif
