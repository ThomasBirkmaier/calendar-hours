import HoursScreen
import SwiftUI

/// A place of the list of all calendars: a dot, a name and its hours below a hairline.
struct CalendarCellView: View {
    private static let gap = 8.0

    /// What stands there.
    let content: CalendarCell.Content
    /// The room for the dot, or nil for none.
    let space: CalendarCell.Space?
    @Environment(\.palette)
    private var palette
    @Environment(\.displayScale)
    private var density

    var body: some View {
        HStack(spacing: 0) {
            switch content {
            case .calendar(let figure): calendar(figure)
            case .more(let count):
                Spacer(minLength: 0)
                hours(count, nil, .ink)
            }
        }
        .frame(maxHeight: .infinity)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(palette.color(of: .line))
                .frame(height: PixelGrid(density: density).width(LineWidth.hair))
        }
    }

    @ViewBuilder
    private func calendar(_ figure: OtherCalendarFigure) -> some View {
        if let space {
            CalendarDot(calendar: .device(figure.id), size: space.dot)
                .frame(width: space.name, alignment: .leading)
        }
        Text(verbatim: figure.name)
            .lettering(HomeDesign.Size.small, .regular, .soft)
            .modifier(OnMiddle())
        Spacer(minLength: Self.gap)
        hours(
            figure.hours.text ?? "",
            figure.hoursNumber,
            figure.hours.content == nil ? .soft : .ink,
        )
    }

    private func hours(_ text: String, _ number: Double?, _ tone: Tone) -> some View {
        FigureText(text: text, number: number)
            .lettering(HomeDesign.Size.small, .semibold, tone)
            .fixedSize()
            .modifier(OnMiddle())
    }
}
