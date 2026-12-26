import HoursScreen
import SwiftUI

/// Lets VoiceOver speak a view as one element, in words of its own.
struct Spoken: ViewModifier {
    /// What it speaks.
    let words: String
    /// Whether what a tap opens is there, or nil when a tap opens nothing here.
    let state: SpokenHome.Element.Disclosure?
    /// Does what a tap does, or nil when there is nothing to tap.
    let act: (() -> Void)?

    func body(content: Content) -> some View {
        let view =
            content
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: words))
            .accessibilityValue(Text(verbatim: state?.words ?? ""))
        if let act {
            view.accessibilityAddTraits(.isButton).accessibilityAction { act() }
        } else {
            view.accessibilityAddTraits(.isStaticText)
        }
    }
}
