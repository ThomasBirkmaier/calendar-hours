#if os(iOS)
    import HoursScreen
    import SwiftUI

    extension View {
        /// Changes nothing, because the system itself leads a keyboard to the buttons here.
        func answersKeys(_: Tap?, isSeen _: Bool, _: () -> Void) -> some View { self }

        /// Changes nothing either at the box of a figure.
        func answersKeys(
            for _: SpokenHome.Element.Subject,
            isSeen _: Bool,
            _: () -> Void,
        ) -> some View { self }
    }
#endif
