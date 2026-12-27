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
    @Environment(\.widgetRenderingMode)
    private var mode

    private var palette: TonePalette {
        let tones = TonePalette(scheme, contrast)
        if shape.isOnWallpaper { return tones.onWallpaper() }
        return mode == .vibrant ? tones.withoutHue() : tones
    }

    /// What lies behind everything, which is nothing where the system gives the ground itself.
    private var ground: Color {
        shape.isOnWallpaper || mode == .vibrant ? .clear : palette.card
    }

    var body: some View {
        Group {
            if shape == .line { line } else { picture }
        }
        .environment(\.palette, palette)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(page.spoken)
        .containerBackground(ground, for: .widget)
    }

    /// The texts as they are, because the system arranges the line above the time itself.
    private var line: some View {
        ViewThatFits {
            // The cause tells the role of the calendar if there is room for it.
            if page.rows.isEmpty, let note = page.note { Text(verbatim: note.text) }
            Text(verbatim: page.text)
        }
    }

    private var picture: some View {
        GeometryReader { space in
            let room = WidgetRoom(of: space.size, hasRows: !shape.isOnWallpaper)
            content(in: room.size, PixelGrid(density: density * room.part))
                .frame(width: room.size.width, height: room.size.height)
                .scaleEffect(room.part, anchor: .topLeading)
        }
    }

    @ViewBuilder
    private func content(in size: CGSize, _ grid: PixelGrid) -> some View {
        let measures = WidgetMeasures(size: size, grid: grid)
        switch shape {
        case .small: SmallView(page: page, measures: measures)
        case .medium: MediumView(page: page, measures: measures)
        case .rectangle: RectangleView(page: page, size: size, grid: grid)
        case .circle: CircleView(page: page, size: size, grid: grid)
        case .line: line
        }
    }
}
