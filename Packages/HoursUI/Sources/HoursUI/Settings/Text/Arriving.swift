import SwiftUI

/// Lets a sentence come from a little below when the settings open for the first time.
struct Arriving: ViewModifier {
    private typealias Design = SettingsDesign.FirstStart

    /// Which one it is, from the top to the bottom, or nil to be there at once.
    let place: Int?
    @State
    private var hasCome = false
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion

    func body(content: Content) -> some View {
        let isThere = hasCome || place == nil || reducesMotion
        content
            .opacity(isThere ? 1 : 0)
            .offset(y: isThere ? 0 : Design.lower)
            .onAppear {
                let delay = Design.delay + Design.step * Double(place ?? 0)
                withAnimation(.easeOut(duration: Design.comes).delay(delay)) { hasCome = true }
            }
    }
}
