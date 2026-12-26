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
    @Environment(\.settingsSizes)
    private var sizes
    @Environment(\.textScale)
    private var scale
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion

    var body: some View {
        ChoiceNameLayout(
            row: sizes.box(sizes.choice, scale),
            scale: scale * sizes.letters,
        ) {
            Text(verbatim: name)
                .modifier(
                    WrappedLettering(
                        size: sizes.name,
                        tone: tone,
                        line: Design.line * scale * sizes.letters,
                    )
                )
            if let mark {
                Text(verbatim: mark)
                    .lettering(sizes.note, .regular, .soft)
                    .transition(.opacity.animation(.easeOut(duration: Design.goes)))
            }
            if let evidence {
                Text(verbatim: evidence)
                    .lettering(sizes.evidence, .regular, .soft)
                    .layoutValue(key: ChoiceNameLayout.Below.self, value: Design.evidence)
            }
        }
        .animation(reducesMotion ? nil : .calm(Design.moves), value: mark)
        // Only what happens in the row takes this time, not the way that the row moves meanwhile.
        .geometryGroup()
    }
}
