import HoursScreen
import SwiftUI

/// The ground of the sheet of a day with the hairline around it.
struct SheetGround: View {
    @Environment(\.palette)
    private var palette
    @Environment(\.displayScale)
    private var density

    var body: some View {
        let sheet = RoundedRectangle(cornerRadius: SheetDesign.corner, style: .circular)
        let width = PixelGrid(density: density).width(LineWidth.hair)
        sheet
            .fill(palette.color(of: .pane))
            .overlay { sheet.strokeBorder(palette.color(of: .edge), lineWidth: width) }
    }
}
