import SwiftUI

/// The place at the bottom of the list in which the buttons of glass float above the texts.
///
/// Nothing can be seen in it. The system blurs the texts below a bar only when something is drawn
/// there, so it has a colour, as good as clear.
struct ListEdge: View {
    private static let trace = 0.01

    @Environment(\.palette)
    private var palette

    var body: some View {
        palette.ground.opacity(Self.trace)
            .frame(height: ListDesign.edge)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
