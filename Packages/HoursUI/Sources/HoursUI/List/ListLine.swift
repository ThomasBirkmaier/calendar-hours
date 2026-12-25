import HoursScreen
import SwiftUI

/// The hairline between two groups of the list.
struct ListLine: View {
    @Environment(\.palette)
    private var palette
    @Environment(\.displayScale)
    private var density

    var body: some View {
        Rectangle()
            .fill(palette.color(of: .line))
            .frame(height: PixelGrid(density: density).width(LineWidth.hair))
            .accessibilityHidden(true)
    }
}
