#if os(macOS)
    import SwiftUI

    extension View {
        /// Lets the Tab key go through all stops inside before it goes on to those beside them.
        ///
        /// Otherwise it goes from the top to the bottom across the whole window.
        ///
        /// - Returns: The view.
        func keepsKeysTogether() -> some View { focusSection() }
    }
#endif
