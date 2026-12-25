import SwiftUI

/// The place of a sentence that is not always there, which has no height while it is not.
///
/// The place opens and closes, while the sentence fades where it stands.
struct SentenceSlot<Content: View>: View {
    private typealias Change = SettingsDesign.Change

    /// Whether the sentence is there.
    let isThere: Bool
    /// The sentence with what belongs to it.
    @ViewBuilder
    let content: Content
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion

    var body: some View {
        Unfolded(part: isThere ? 1 : 0, height: nil) {
            // Without this room the place would have nothing left to close evenly.
            KeptRoom(isThere: isThere) {
                content
                    .fades(
                        in: reducesMotion ? .crossing : .even(Change.goalComes),
                        out: reducesMotion ? .crossing : .even(Change.goalGoes),
                    )
            }
        }
        .animation(reducesMotion ? nil : .gliding(Change.goal), value: isThere)
    }
}
