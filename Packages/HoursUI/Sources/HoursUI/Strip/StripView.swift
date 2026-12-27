import HoursScreen
import SwiftUI

/// The part of the screen that fingers, trackpads and wheels move the weeks with.
///
/// Nothing in it can be seen. Its surface follows the hand and gives it its momentum, and the
/// canvas in front of it draws the weeks.
struct StripView: View {
    /// The session whose weeks move.
    let session: Session
    @State
    private var scroll: StripScroll

    /// Whether a pointer reads the figures of a week on the strip, so that VoiceOver has to too.
    private var isInWindow: Bool { session.screen.room.hasTitleBar }

    var body: some View {
        let strip = session.strip
        StripSurface(scroll: scroll, session: session)
            .onAppear { scroll.appear() }
            .accessibilityElement()
            .accessibilityLabel(strip.name)
            .accessibilityValue(isInWindow ? strip.valueWithFigures : strip.value)
            .accessibilityAddTraits(isInWindow ? .isStaticText : [])
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: session.take(strip.next)
                case .decrement: session.take(strip.previous)
                @unknown default: break
                }
            }
            .accessibilityAction(.escape) { session.take(.back) }
            .accessibilityIdentifier("strip")
            .overlay(alignment: .topLeading) { probes }
    }

    private var probes: some View {
        HStack {
            probe("plain")
            probe("adjustable").accessibilityAdjustableAction { _ in session.take(.back) }
            probe("escapable").accessibilityAction(.escape) { session.take(.back) }
            probe("text").accessibilityAddTraits(.isStaticText)
                .accessibilityAdjustableAction { _ in session.take(.back) }
            probe("updating").accessibilityAddTraits(.updatesFrequently)
        }
    }

    /// Creates the part of the screen for a session.
    init(session: Session) {
        self.session = session
        _scroll = State(initialValue: StripScroll(session: session, clock: ContinuousClock()))
    }

    private func probe(_ name: String) -> some View {
        let side = 20.0
        return Color.clear.frame(width: side, height: side)
            .accessibilityElement()
            .accessibilityLabel(name)
            .accessibilityValue("value of \(name)")
            .accessibilityIdentifier("probe \(name)")
    }
}
