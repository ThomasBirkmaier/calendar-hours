#if os(iOS)
    import SwiftUI

    /// Tells each time that the person comes to the app or leaves it.
    struct AppFront: ViewModifier {
        /// Whether the system stops the app soon after the person has left it.
        static let stopsBehind = true

        /// Takes whether the person uses the app now.
        let comes: (Bool) -> Void
        @Environment(\.scenePhase)
        private var phase

        func body(content: Content) -> some View {
            content.onChange(of: phase, initial: true) { comes($1 == .active) }
        }
    }
#endif
