import HoursScreen
import SwiftUI

/// The notices between the buttons at the foot of the screen, unless a window has a bar for them.
struct FootNotices: View {
    /// What has to be said, mostly nothing.
    let notices: [Notice]
    /// Where the buttons leave room for them.
    let box: CGRect
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(WindowBar.self)
    private var bar: WindowBar?

    var body: some View {
        if bar == nil {
            Board {
                NoticesView(notices: notices, take: take)
                    .accessibilitySortPriority(VoiceOrder.today)
                    .fills(box)
            }
        }
    }
}
