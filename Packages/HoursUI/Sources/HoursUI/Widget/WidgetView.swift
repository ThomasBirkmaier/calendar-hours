import HoursScreen
import SwiftUI
import WidgetKit

/// A widget in the arrangement and in the tones that belong to its size.
struct WidgetView: View {
    /// The figures and the words.
    let page: WidgetPage
    /// Whether it shows the days on site of the month instead of the hours.
    let isOfMonth: Bool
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
    private var glance: Glance? {
        isOfMonth ? Glance(monthOf: page) : Glance(weekOf: page)
    }

    /// Why there is no figure at all, or nil.
    private var cause: WidgetPage.Note? {
        glance?.isWithheld ?? true ? page.note : nil
    }

    /// The sentences that VoiceOver speaks.
    ///
    /// Those of the page itself tell of the week and the year as well.
    var spoken: String {
        guard isOfMonth else { return page.spoken }
        return [glance?.spoken, page.note?.spoken ?? page.age?.spoken].compactMap(\.self)
            .joined(separator: ". ")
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
        .accessibilityLabel(spoken)
        .containerBackground(shape.isOnWallpaper ? .clear : palette.card, for: .widget)
    }

    @ViewBuilder
    private func content(in size: CGSize, _ grid: PixelGrid) -> some View {
        let measures = WidgetMeasures(size: size, grid: grid)
        switch shape {
        case .small:
            SmallView(glance: glance, cause: cause?.text, words: page.words, measures: measures)
        case .medium: MediumView(page: page, measures: measures)
        case .rectangle: RectangleView(page: page, size: size, grid: grid)
        case .circle:
            CircleView(glance: glance, cause: cause?.short, size: size, grid: grid)
        case .line:
            ViewThatFits {
                // The cause tells the role of the calendar if there is room for it.
                if page.rows.isEmpty, let note = page.note { Text(verbatim: note.text) }
                Text(verbatim: page.text)
            }
        }
    }
}
