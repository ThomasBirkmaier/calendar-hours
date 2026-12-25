#if os(macOS)
    import HoursScreen
    import SwiftUI

    extension View {
        /// Lets the keys reach a button of the content, with a ring in the form of its box.
        ///
        /// - Parameters:
        ///   - tap: What a click asks for, or nil when it only turns a page.
        ///   - isSeen: Whether the button is there to be used, and not only on its way out.
        ///   - act: Does what a click does.
        /// - Returns: The button.
        func answersKeys(_ tap: Tap?, isSeen: Bool, _ act: @escaping () -> Void) -> some View {
            modifier(FigureKeys(tap: tap, isSeen: isSeen, act: act))
        }
    }
#endif
