import HoursScreen
import SwiftUI

/// The one button on a page without figures: a filled capsule, which is not glass.
struct FilledButtonStyle: ButtonStyle {
    private typealias Design = AccessDesign.Button

    /// How large it is.
    let sizes: AccessSizes
    @Environment(\.palette)
    private var palette
    @Environment(\.textScale)
    private var scale

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: sizes.detail * scale, weight: .semibold))
            .foregroundStyle(palette.color(of: .siteText))
            .padding(.horizontal, Design.side)
            .padding(.vertical, sizes.air)
            .frame(minHeight: sizes.button)
            .background(palette.color(of: .site), in: .capsule)
            .opacity(configuration.isPressed ? Design.pressed : 1)
    }
}
