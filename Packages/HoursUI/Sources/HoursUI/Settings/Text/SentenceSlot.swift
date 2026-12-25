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
    /// How high the sentence was at last, so that its place closes evenly without it.
    @State
    private var height = 0.0
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion

    var body: some View {
        Unfolded(part: isThere ? 1 : 0, height: nil) {
            ZStack(alignment: .topLeading) {
                Color.clear
                    .frame(height: isThere ? 0 : height)
                    .animation(nil, value: isThere)
                if isThere {
                    content
                        .onGeometryChange(for: Double.self) { area in
                            area.size.height
                        } action: { new in
                            height = new
                        }
                        .fades(
                            in: reducesMotion ? .crossing : .even(Change.goalComes),
                            out: reducesMotion ? .crossing : .even(Change.goalGoes),
                        )
                }
            }
        }
        .animation(reducesMotion ? nil : .gliding(Change.goal), value: isThere)
    }
}
