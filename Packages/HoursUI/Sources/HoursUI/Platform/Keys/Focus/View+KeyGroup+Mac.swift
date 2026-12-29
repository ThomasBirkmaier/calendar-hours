#if os(macOS)
    import Foundation
    import SwiftUI

    extension View {
        /// Lets the Tab key go through all stops inside before it goes on to those beside them.
        ///
        /// Otherwise it goes from the top to the bottom across the whole window.
        ///
        /// - Returns: The view.
        func keepsKeysTogether() -> some View { focusSection() }

        /// Does the same when an option of the app asks for it.
        ///
        /// - Returns: The view.
        @ViewBuilder
        func keepsKeysTogetherOnTrial() -> some View {
            if UserDefaults.standard.bool(forKey: "grouped") { focusSection() } else { self }
        }
    }
#endif
