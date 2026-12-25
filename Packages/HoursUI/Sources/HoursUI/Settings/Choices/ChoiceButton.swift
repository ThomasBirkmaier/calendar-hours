import HoursScreen
import SwiftUI

/// A button for a choice, which VoiceOver speaks as one sentence and as selected or not.
struct ChoiceButton<Label: View>: View {
    /// What VoiceOver speaks.
    let spoken: String
    /// Whether it is chosen.
    let isChosen: Bool
    /// What a tap changes.
    let change: SettingsChange
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    /// What stands there.
    @ViewBuilder
    let label: Label

    var body: some View {
        Button {
            take(.change(change))
        } label: {
            label.padding(.horizontal, SettingsDesign.Question.over)
        }
        .buttonStyle(PressStyle())
        .answersKeys(.change(change), isSeen: true) { take(.change(change)) }
        .padding(.horizontal, -SettingsDesign.Question.over)
        .accessibilityLabel(Text(verbatim: spoken))
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }
}
