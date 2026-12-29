#if os(iOS)
    import SwiftUI

    extension View {
        /// Changes nothing, because the system itself leads a keyboard here.
        func keepsKeysTogether() -> some View { self }
    }
#endif
