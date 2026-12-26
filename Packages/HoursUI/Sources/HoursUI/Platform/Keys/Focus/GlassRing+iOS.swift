#if os(iOS)
    import HoursScreen
    import SwiftUI

    /// Draws nothing, because the strip of a phone has the ring of the system.
    struct GlassRing: ViewModifier {
        /// The glass.
        let runner: Runner

        func body(content: Content) -> some View { content }
    }
#endif
