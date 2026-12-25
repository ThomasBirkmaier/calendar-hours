import HoursScreen
import SwiftUI

/// The part of the screen that fingers, trackpads and wheels move the weeks with.
///
/// Nothing in it can be seen. Its surface gives the hand its momentum, and the canvas in front of
/// it draws the weeks.
struct StripView: View {
    /// The session whose weeks move.
    let session: Session
    @State
    private var scroll: StripScroll

    var body: some View {
        let strip = session.strip
        StripSurface(scroll: scroll, session: session)
            .onAppear { scroll.appear() }
            .contentShape(.rect)
            .gesture(TouchGesture { scroll.follow($0) })
            .accessibilityElement()
            .accessibilityLabel(strip.name)
            .accessibilityValue(strip.value)
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: session.take(strip.next)
                case .decrement: session.take(strip.previous)
                @unknown default: break
                }
            }
            .accessibilityAction(.escape) { session.take(.back) }
            .accessibilityIdentifier("strip")
    }

    /// Creates the part of the screen for a session.
    init(session: Session) {
        self.session = session
        _scroll = State(initialValue: StripScroll(session: session, clock: ContinuousClock()))
    }
}
