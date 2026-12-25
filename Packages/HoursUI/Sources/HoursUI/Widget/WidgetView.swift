import HoursScreen
import SwiftUI
import WidgetKit

/// A widget in the arrangement and in the tones that belong to its size.
struct WidgetView: View {
    /// The figures and the words.
    let page: WidgetPage
    /// The size of the widget.
    let shape: WidgetShape
    @Environment(\.colorScheme)
    private var scheme
    @Environment(\.colorSchemeContrast)
    private var contrast
    @Environment(\.displayScale)
    private var density

    private var palette: TonePalette {
        let tones = TonePalette(scheme, contrast)
        return shape.isOnWallpaper ? tones.onWallpaper() : tones
    }

    var body: some View {
        GeometryReader { space in
            let room = WidgetRoom(of: space.size, hasRows: !shape.isOnWallpaper)
            content(in: room.size, PixelGrid(density: density * room.part))
                .frame(width: room.size.width, height: room.size.height)
                .scaleEffect(room.part, anchor: .topLeading)
        }
        .environment(\.palette, palette)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(page.spoken)
        .containerBackground(shape.isOnWallpaper ? .clear : palette.card, for: .widget)
    }

    @ViewBuilder
    private func content(in size: CGSize, _ grid: PixelGrid) -> some View {
        let measures = WidgetMeasures(size: size, grid: grid)
        switch shape {
        case .small: SmallView(page: page, measures: measures)
        case .medium: MediumView(page: page, measures: measures)
        case .rectangle: RectangleView(page: page, size: size, grid: grid)
        case .circle: CircleView(page: page, size: size, grid: grid)
        case .line:
            ViewThatFits {
                // The cause tells the role of the calendar if there is room for it.
                if page.rows.isEmpty, let note = page.note { Text(verbatim: note.text) }
                Text(verbatim: page.text)
            }
        }
    }
}
