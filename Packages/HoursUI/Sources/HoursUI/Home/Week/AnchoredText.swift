import HoursScreen
import SwiftUI

/// A text that stands on one line where the picture has put it.
struct AnchoredText: View {
    /// The text.
    let text: String
    /// Where it stands and how it is written.
    let anchor: TextAnchor
    /// The room for it, or nil when it takes what it needs.
    let width: Double?

    var body: some View {
        Text(verbatim: text)
            .modifier(AnchorLettering(anchor: anchor))
            .fixedSize(horizontal: width == nil, vertical: false)
            .opacity(anchor.opacity)
            .stands(TextPlace(anchor, width: width ?? 0))
    }
}
