#if os(iOS)
    import HoursScreen
    import SwiftUI

    extension View {
        /// Changes nothing, because the system itself leads a keyboard to the buttons here.
        func answersKeys(_: Step, _: () -> Void) -> some View { self }
    }
#endif
