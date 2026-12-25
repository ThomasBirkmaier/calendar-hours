#if os(macOS)
    import HoursScreen
    import SwiftUI

    extension View {
        /// Lets Return do on a figure what Space does, and gives the ring the form of its box.
        ///
        /// The days have a stop of their own, so none of them is one.
        ///
        /// - Parameters:
        ///   - step: What a click does.
        ///   - act: Does it.
        /// - Returns: The button of the figure.
        func answersKeys(_ step: Step, _ act: @escaping () -> Void) -> some View {
            let isDay = if case .day = step { true } else { false }
            return contentShape(.focusEffect, .rect(cornerRadius: PressFill.corner))
                .onKeyPress(.return) {
                    act()
                    return .handled
                }
                .focusable(!isDay, interactions: .activate)
        }
    }
#endif
