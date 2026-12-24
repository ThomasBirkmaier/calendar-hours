import HoursScreen
import SwiftUI

/// Something that nobody sees and VoiceOver speaks.
struct SpokenView: View {
    /// What it speaks and what it does.
    let element: SpokenHome.Element
    /// Does what a tap asks for.
    let take: (Tap) -> Void

    private var state: Text {
        switch element.disclosure {
        case .open: Text("Open")
        case .closed: Text("Closed")
        case nil: Text(verbatim: "")
        }
    }

    var body: some View {
        let view = Color.clear
            .accessibilityElement()
            .accessibilityLabel(Text(verbatim: element.spoken))
            .accessibilityValue(state)
        if let tap = element.tap {
            view.accessibilityAddTraits(.isButton).accessibilityAction { take(tap) }
        } else {
            view.accessibilityAddTraits(.isStaticText)
        }
    }
}
