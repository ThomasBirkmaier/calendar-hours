#if os(macOS)
    import SwiftUI

    extension EnvironmentValues {
        /// What takes the keys now, for everything that hands the focus on, or nil outside of a
        /// window that has keys.
        @Entry
        var contentStop: FocusState<ContentStop?>.Binding?
        /// Whether the person goes by keys, so that they want to see where the focus is.
        @Entry
        var showsFocus = false
    }
#endif
