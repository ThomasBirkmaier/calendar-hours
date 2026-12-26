#if os(iOS)
    import HoursScreen
    import SwiftUI

    /// Draws nothing, because no key moves the strip of a phone.
    struct GlassRing: ViewModifier {
        /// The glass.
        let runner: Runner

        func body(content: Content) -> some View { content }
    }
#endif
