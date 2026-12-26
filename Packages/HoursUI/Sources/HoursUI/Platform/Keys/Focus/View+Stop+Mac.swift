#if os(macOS)
    import SwiftUI

    extension View {
        /// Lets a view that takes the focus be one of the stops of the content, without the ring of
        /// the system.
        ///
        /// - Parameters:
        ///   - stop: Which one it is.
        ///   - focus: What has the focus, or nil where nothing hands it on.
        /// - Returns: The view.
        @ViewBuilder
        func stands(for stop: ContentStop, in focus: FocusState<ContentStop?>.Binding?)
            -> some View
        {
            if let focus {
                focused(focus, equals: stop).focusEffectDisabled()
            } else {
                self
            }
        }
    }
#endif
