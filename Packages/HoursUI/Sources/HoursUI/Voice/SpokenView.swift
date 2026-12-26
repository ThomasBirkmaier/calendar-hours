import HoursScreen
import SwiftUI

/// Something that nobody sees and VoiceOver speaks.
struct SpokenView: View {
    /// What it speaks and what it does.
    let element: SpokenHome.Element
    /// Does what a tap asks for.
    let take: (Tap) -> Void

    var body: some View {
        Color.clear.modifier(
            Spoken(
                words: element.spoken,
                state: element.disclosure,
                act: element.tap.map { tap in { take(tap) } },
            )
        )
    }
}
