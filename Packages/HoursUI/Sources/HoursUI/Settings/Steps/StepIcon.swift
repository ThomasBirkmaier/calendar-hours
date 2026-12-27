import HoursScreen
import SwiftUI

/// The icon of a small button, drawn with thin lines.
struct StepIcon: View {
    /// What the icon shows.
    let sign: StepSign
    @Environment(\.palette)
    private var palette
    @Environment(\.settingsSizes)
    private var sizes
    @Environment(\.signScale)
    private var scale

    private var cross: Double { sizes.cross / sizes.signs }

    private var size: CGSize {
        switch sign {
        case .less, .more: CGSize(width: StepDesign.sign, height: StepDesign.sign)
        case .earlier, .later:
            CGSize(width: StepDesign.chevron.half, height: StepDesign.chevron)
        case .cross: CGSize(width: cross, height: cross)
        }
    }

    var body: some View {
        sign.stroke(
            palette.color(of: sign == .cross ? .soft : .ink),
            style: StrokeStyle(
                lineWidth: StepDesign.line * scale,
                lineCap: .round,
                lineJoin: .round,
            ),
        )
        .frame(width: size.width * scale, height: size.height * scale)
    }
}
