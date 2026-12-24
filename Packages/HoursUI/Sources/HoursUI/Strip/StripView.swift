import HoursScreen
import SwiftUI

/// The part of the screen that fingers, trackpads and wheels move the weeks with.
///
/// Nothing in it can be seen. The scroll view gives the touches their momentum, and the canvas in
/// front of it draws the weeks.
struct StripView: View {
    /// The session whose weeks move.
    let session: Session
    @State
    private var scroll: StripScroll

    var body: some View {
        let strip = session.strip
        ScrollView(.horizontal) {
            Color.clear.frame(width: StripScroll.width)
        }
        .scrollIndicators(.hidden)
        .scrollPosition($scroll.position)
        .scrollTargetBehavior(session.landing)
        .onScrollGeometryChange(for: Double.self) { geometry in
            geometry.contentOffset.x + geometry.contentInsets.leading
        } action: { _, offset in
            scroll.move(to: offset)
        }
        .onScrollPhaseChange { scroll.change(from: $0, to: $1) }
        .onAppear { scroll.appear() }
        .contentShape(.rect)
        .gesture(TouchGesture { scroll.follow($0) })
        .accessibilityElement()
        .accessibilityLabel(strip?.name ?? "")
        .accessibilityValue(strip?.value ?? "")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: strip.map { session.take($0.next) }
            case .decrement: strip.map { session.take($0.previous) }
            @unknown default: break
            }
        }
        .accessibilityHidden(strip == nil)
        .accessibilityIdentifier("strip")
    }

    /// Creates the part of the screen for a session.
    init(session: Session) {
        self.session = session
        _scroll = State(initialValue: StripScroll(session: session, clock: ContinuousClock()))
    }
}
