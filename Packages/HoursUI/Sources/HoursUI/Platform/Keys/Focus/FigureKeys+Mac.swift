#if os(macOS)
    import HoursScreen
    import SwiftUI

    /// Makes a button of the content a stop of the Tab key, where Return does what Space does.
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
        @Environment(\.accessibilityReduceMotion)
        private var reducesMotion

        private var isStop: Bool { if case .step(.day) = tap { false } else { isSeen } }

        func body(content: Content) -> some View {
            content
                .contentShape(.focusEffect, .rect(cornerRadius: PressFill.corner))
                .focusable(isStop, interactions: .activate)
                .focused(stop, equals: .button(tap))
                // Further inside, it would not be asked.
                .onKeyPress(.return, phases: .down) { press in
                    guard press.modifiers.isDisjoint(with: ContentKey.others) else {
                        return .ignored
                    }
                    act()
                    return .handled
                }
                .onChange(of: isStop) { if !isStop { handOn() } }
                // Without motion, the button that has taken its place has the focus by then.
                .onDisappear { if !reducesMotion { handOn() } }
        }

        private func handOn() {
            if stop.wrappedValue == .button(tap) { ContentFocus.giveBack(stop) }
        }
    }
#endif
