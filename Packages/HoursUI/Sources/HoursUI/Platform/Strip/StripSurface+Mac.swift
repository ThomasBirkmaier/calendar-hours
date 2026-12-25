#if os(macOS)
    import SwiftUI

    /// The place where a click, a pressed pointer, a trackpad and a wheel move the weeks.
    ///
    /// Nothing in it can be seen.
    struct StripSurface: View {
        @State
        private var hand: StripHand
        /// Whether the pointer holds the strip.
        @State
        private var isHeld = false
        private let session: Session

        var body: some View {
            Color.clear
                .contentShape(.rect)
                .gesture(ClickGesture { hand.click(at: $0, time: $1) })
                .gesture(
                    PointerGesture { drag in
                        isHeld = drag.stage == .begins || drag.stage == .goesOn
                        hand.follow(drag)
                    }
                )
                .pointerStyle(isHeld ? .grabActive : .grabIdle)
                .background { WheelReader { hand.follow($0) } }
                .modifier(StripFocus(session: session))
                .onDisappear { hand.end() }
        }

        /// Creates the place.
        ///
        /// - Parameters:
        ///   - scroll: Tells the session what a hand does.
        ///   - session: The session whose weeks move.
        init(scroll: StripScroll, session: Session) {
            self.session = session
            _hand = State(
                initialValue: StripHand(
                    session,
                    moving: scroll,
                    timer: DisplayTimer(),
                    clock: ContinuousClock(),
                )
            )
        }
    }
#endif
