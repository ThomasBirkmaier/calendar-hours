#if os(macOS)
    import HoursScreen
    import SwiftUI

    /// The button in the bar of the window that leads back to today, with a chevron on the side on
    /// which today lies.
    struct TodayItem: View {
        /// The words and where today lies.
        let way: WayToToday
        /// Does what a click asks for.
        let take: (Tap) -> Void

        var body: some View {
            Button {
                if let tap = way.button.tap { take(tap) }
            } label: {
                HStack {
                    if !way.isAhead { Image(systemName: "chevron.left") }
                    Text(verbatim: way.button.text)
                    if way.isAhead { Image(systemName: "chevron.right") }
                }
            }
            .help(Text(verbatim: way.button.spoken))
            .accessibilityLabel(Text(verbatim: way.button.spoken))
            .accessibilityIdentifier("today")
        }
    }
#endif
