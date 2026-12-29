#if os(macOS)
    import HoursScreen
    import SwiftUI

    /// The button in the bar of the window that sets what the app proposes at the first start, in
    /// the place of the gear.
    struct StartItem: View {
        /// What it says and does.
        let text: TapText
        /// Does what a click asks for.
        let take: (Tap) -> Void

        var body: some View {
            Button(text.text) {
                if let tap = text.tap { take(tap) }
            }
            .buttonStyle(.glassProminent)
            .accessibilityLabel(Text(verbatim: text.spoken))
            .accessibilityIdentifier("start")
        }
    }
#endif
