#if os(macOS)
    import HoursScreen
    import SwiftUI

    /// Makes a button of the content a stop of the Tab key, where Space and Return do what a click
    /// does.
    ///
    /// The days have a stop of their own, so none of them is one.
    struct FigureKeys: ViewModifier {
        /// What a click asks for, or nil when it only turns a page.
        let tap: Tap?
        /// Whether the button is there to be used, and not only on its way out.
        let isSeen: Bool
        /// Does what a click does.
        let act: () -> Void
        @Environment(\.contentStop)
        private var stop

        private var isStop: Bool { if case .step(.day) = tap { false } else { isSeen } }

        func body(content: Content) -> some View {
            content
                .focusable(isStop, interactions: .activate)
                .stands(for: .button(tap), in: stop)
                .modifier(FocusRing(stop: .button(tap), form: PressFill.form))
                .onChange(of: tap) { last, next in
                    // It is the same button, but the click now asks for something else.
                    if let stop, stop.wrappedValue == .button(last) {
                        stop.wrappedValue = .button(next)
                    }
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
