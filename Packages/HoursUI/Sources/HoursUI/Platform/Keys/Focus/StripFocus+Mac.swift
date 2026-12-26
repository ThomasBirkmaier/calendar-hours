#if os(macOS)
    import SwiftUI

    /// Lets the strip take the keys, and gives it the focus at the start.
    ///
    /// Its ring lies around the glass, see `GlassRing`.
    struct StripFocus: ViewModifier {
        @Environment(\.contentStop)
        private var stop

        func body(content: Content) -> some View {
            content
                .focusable(interactions: .edit)
                .stands(for: .strip, in: stop)
                // The strip appears only once the window has a size, too late for a default focus.
                .onAppear { stop?.wrappedValue = .strip }
        }
    }
#endif
