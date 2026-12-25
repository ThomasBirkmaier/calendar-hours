import SwiftUI

/// Lets a sentence come from a little below, some time after its place is there.
struct Arriving: ViewModifier {
    private typealias Design = SettingsDesign.FirstStart

    /// How long it waits, in seconds, or nil to be there at once.
    ///
    /// Only what it is at first counts.
    @State
    private var delay: Double?
    @State
    private var hasCome = false
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion

    /// Creates the way of a sentence.
    ///
    /// - Parameter delay: How long it waits, in seconds, or nil to be there at once.
    init(after delay: Double?) {
        _delay = State(initialValue: delay)
    }

    func body(content: Content) -> some View {
        let isThere = hasCome || delay == nil || reducesMotion
        content
            .opacity(isThere ? 1 : 0)
            .offset(y: isThere ? 0 : Design.lower)
            .onAppear {
                let change = Animation.easeOut(duration: Design.comes).delay(delay ?? 0)
                withAnimation(change) { hasCome = true }
            }
    }
}
