import HoursScreen
import SwiftUI

/// The one button on a page without figures: a filled capsule, which is not glass.
struct FilledButtonStyle: ButtonStyle {
    private typealias Design = AccessDesign.Button

    @Environment(\.palette)
    private var palette
    @Environment(\.textScale)
    private var scale

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: HomeDesign.Size.name * scale, weight: .semibold))
            .foregroundStyle(palette.color(of: .siteText))
            .padding(.horizontal, Design.side)
            .padding(.vertical, Design.air)
            .frame(minHeight: Design.height)
            .background(palette.color(of: .site), in: .capsule)
            .opacity(configuration.isPressed ? Design.pressed : 1)
    }
}
