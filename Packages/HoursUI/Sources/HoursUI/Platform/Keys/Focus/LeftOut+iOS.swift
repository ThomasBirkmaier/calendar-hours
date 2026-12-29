#if os(iOS)
    import SwiftUI

    /// Changes nothing here.
    struct LeftOut: ViewModifier {
        /// The option.
        let key: String

        func body(content: Content) -> some View { content }
    }
#endif
