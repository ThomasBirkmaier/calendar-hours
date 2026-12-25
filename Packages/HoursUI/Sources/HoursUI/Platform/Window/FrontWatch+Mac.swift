#if os(macOS)
    import SwiftUI

    /// Tells the screen whether its window lies in front of those of other apps.
    struct FrontWatch: ViewModifier {
        @Environment(\.appearsActive)
        private var appearsActive

        func body(content: Content) -> some View {
            content
                .environment(\.isInFront, appearsActive)
                // The first click on a window behind others only brings it to the front.
                .allowsWindowActivationEvents(false)
        }
    }
#endif
