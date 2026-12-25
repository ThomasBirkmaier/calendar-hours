import HoursScreen
import SwiftUI

/// Something in the list that a tap opens or closes, spoken as one sentence.
struct ListButton<Label: View>: View {
    /// What VoiceOver speaks.
    let spoken: String
    /// Whether what a tap opens is there, or nil when a tap opens nothing here.
    let state: SpokenHome.Element.Disclosure?
    /// What a tap does.
    let step: Step
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    /// What stands there.
    @ViewBuilder
    let label: Label

    var body: some View {
        Button {
            take(.step(step))
        } label: {
            label
                .padding(.vertical, ListDesign.air)
                .frame(maxWidth: .infinity, minHeight: ListDesign.box, alignment: .leading)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: spoken))
        .accessibilityValue(state?.spoken ?? Text(verbatim: ""))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { take(.step(step)) }
    }
}
