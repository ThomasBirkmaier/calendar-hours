import HoursScreen
import SwiftUI

/// What the app says although the figures are there, in the list for large text.
struct NoticeLines: View {
    /// What has to be said.
    let notices: [Notice]
    /// Does what a tap asks for.
    let take: (Tap) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: ListDesign.air) {
            ForEach(notices) { notice in
                if let tap = notice.words.tap {
                    Button(notice.words.text) { take(tap) }
                        .buttonStyle(ListWordStyle(style: .footnote))
                } else {
                    Text(verbatim: notice.words.text).listText(.footnote, .regular, .soft)
                }
            }
        }
        .padding(.vertical, ListDesign.air)
    }
}
