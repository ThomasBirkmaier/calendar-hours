import HoursScreen
import SwiftUI

/// Why figures are absent, and the word that leads to them, in the list.
struct CauseLines: View {
    /// What is wrong.
    let cause: CauseText
    /// Does what a tap asks for.
    let take: (Tap) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: ListDesign.air) {
            Text(verbatim: cause.title)
                .listText(.subheadline, .regular, .soft)
                .accessibilityLabel(Text(verbatim: cause.spoken))
            if let tap = cause.button.tap {
                Button(cause.button.text) { take(tap) }
                    .buttonStyle(ListWordStyle(style: .subheadline))
            }
        }
        .padding(.vertical, ListDesign.air)
    }
}
