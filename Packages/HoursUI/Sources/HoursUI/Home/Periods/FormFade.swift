import HoursScreen
import SwiftUI

/// Fades the name of a period into its short form and back.
///
/// The name of another period takes its place at once, whatever form it has.
struct FormFade: ViewModifier {
    /// The period.
    let name: PeriodName
    /// Whether its short form stands there.
    let isShort: Bool
    /// Whether there are two forms, which is so only in a window.
    let isUsed: Bool

    func body(content: Content) -> some View {
        if isUsed {
            content
                .contentTransition(.opacity)
                .animation(.calm(Springs.sign), value: isShort)
                .id(name)
        } else {
            content
        }
    }
}
