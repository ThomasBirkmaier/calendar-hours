import HoursScreen
import SwiftUI

/// The name of a choice in as many lines as it needs, and below it what has to be said about it.
struct ChoiceName: View {
    private typealias Design = ChoiceDesign.Name

    /// The name.
    let name: String
    /// That the app suggests it, or the account of one of two calendars with the same name, or nil.
    let mark: String?
    /// What speaks for the choice, or nil when this stands beside the name.
    let evidence: String?
    /// The colour of the name.
    let tone: Tone
    @Environment(\.textScale)
    private var scale
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion

    var body: some View {
        ChoiceNameLayout(
            row: SettingsDesign.Question.box(SettingsDesign.Question.choice, scale),
            scale: scale,
        ) {
            Text(verbatim: name)
                .modifier(
                    WrappedLettering(
                        size: HomeDesign.Size.name,
                        tone: tone,
                        line: Design.line * scale,
                    )
                )
            if let mark {
                Text(verbatim: mark)
                    .lettering(HomeDesign.Size.note, .regular, .soft)
                    .transition(.opacity.animation(.easeOut(duration: Design.goes)))
            }
            if let evidence {
                Text(verbatim: evidence)
                    .lettering(HomeDesign.Size.small, .regular, .soft)
                    .layoutValue(key: ChoiceNameLayout.Below.self, value: Design.evidence)
            }
        }
        .animation(reducesMotion ? nil : .calm(Design.moves), value: mark)
        // Only what happens in the row takes this time, not the way that the row moves meanwhile.
        .geometryGroup()
    }
}
