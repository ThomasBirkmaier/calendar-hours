import HoursScreen
import SwiftUI

/// The one button on a page without figures or below the first settings: a filled capsule, which is
/// not glass.
struct FilledButtonStyle: ButtonStyle {
    private typealias Design = AccessDesign.Button

    /// The size of its words.
    let size: Double
    /// Its least height, and its least room above and below large words.
    let height: Double
    let air: Double
    @Environment(\.palette)
    private var palette
    @Environment(\.textScale)
    private var scale

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: size * scale, weight: .semibold))
            .foregroundStyle(palette.color(of: .siteText))
            .padding(.horizontal, Design.side)
            .padding(.vertical, air)
            .frame(minHeight: height)
            .background(palette.color(of: .site), in: .capsule)
            .opacity(configuration.isPressed ? Design.pressed : 1)
    }
}
