#if os(macOS)
    import SwiftUI

    /// The place where a click, a pressed pointer, a trackpad and a wheel move the weeks.
    ///
    /// Nothing in it can be seen.
    struct StripSurface: View {
        /// The session whose weeks move.
        let session: Session
        @State
        private var hand: StripHand
        /// Whether the pointer holds the strip.
        @State
        private var isHeld = false

        var body: some View {
            Color.clear
                .contentShape(.rect)
                .gesture(ClickGesture { hand.click(at: $0, time: $1) })
                .gesture(
                    PointerGesture(press: session.press) { drag in
                        isHeld = drag.stage == .begins || drag.stage == .goesOn
                        hand.follow(drag)
                    }
                )
                .pointerStyle(isHeld ? .grabActive : .grabIdle)
                .modifier(Hovering(read: \.self, tell: session.point))
                .background { WheelReader { hand.follow($0) } }
                .modifier(StripFocus())
                .onDisappear {
                    hand.end()
                    session.press(false)
                }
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
