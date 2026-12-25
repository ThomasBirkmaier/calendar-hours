import SwiftUI

/// Gives everything in a window the colours and the size of text that the person has chosen.
struct Look: ViewModifier {
    @ScaledMetric
    private var text = 1.0
    @Environment(\.colorScheme)
    private var scheme
    @Environment(\.colorSchemeContrast)
    private var contrast

    func body(content: Content) -> some View {
        content
            .environment(\.palette, TonePalette(scheme, contrast))
            .environment(\.textScale, text)
    }
}
