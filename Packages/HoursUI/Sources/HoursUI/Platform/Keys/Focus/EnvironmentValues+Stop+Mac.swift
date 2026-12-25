#if os(macOS)
    import SwiftUI

    extension EnvironmentValues {
        /// What takes the keys now, for everything that hands the focus on.
        @Entry
        var contentStop = FocusState<ContentStop?>().projectedValue
    }
#endif
