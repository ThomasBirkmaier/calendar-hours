import HoursScreen
import SwiftUI

/// The outlines of five days on the empty scale of the strip.
struct EmptyWeek: View {
    private typealias Design = AccessDesign.Week

    private static let days = [
        Design.wide, Design.ordinary, Design.wide, Design.short, Design.shortest,
    ]

    @Environment(\.palette)
    private var palette
    @Environment(\.displayScale)
    private var density

    var body: some View {
        VStack(alignment: .leading, spacing: Design.foot) {
            HStack(spacing: Design.gap) {
                ForEach(Self.days.indices, id: \.self) { index in
                    RoundedRectangle(cornerRadius: Design.corner, style: .circular)
                        .strokeBorder(palette.color(of: .home), lineWidth: LineWidth.plain)
                        .frame(width: Self.days[index], height: Design.height)
                }
            }
            .padding(.leading, AccessDesign.left)
            EmptyScale(grid: PixelGrid(density: density))
        }
        .accessibilityHidden(true)
    }
}
