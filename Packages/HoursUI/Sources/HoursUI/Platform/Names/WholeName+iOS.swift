#if os(iOS)
    import SwiftUI

    /// Does nothing, because no pointer rests on a phone.
    ///
    /// VoiceOver speaks the whole name.
    struct WholeName: ViewModifier {
        /// The name of a calendar.
        let name: String

        func body(content: Content) -> some View { content }
    }
#endif
