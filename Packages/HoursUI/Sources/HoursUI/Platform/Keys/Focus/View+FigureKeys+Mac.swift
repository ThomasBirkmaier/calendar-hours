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
            modifier(FigureKeys(stop: .button(tap), isSeen: isSeen, act: act))
        }

        /// Lets the keys reach the box of a figure.
        ///
        /// The days have a stop of their own, so none of them is one.
        ///
        /// - Parameters:
        ///   - figure: What the figure tells of.
        ///   - isSeen: Whether the keys go to the figures now.
        ///   - act: Does what a click does.
        /// - Returns: The box.
        func answersKeys(
            for figure: SpokenHome.Element.Subject,
            isSeen: Bool,
            _ act: @escaping () -> Void,
        ) -> some View {
            let isDay = if case .day = figure { true } else { false }
            return modifier(FigureKeys(stop: .figure(figure), isSeen: isSeen && !isDay, act: act))
        }
    }
#endif
