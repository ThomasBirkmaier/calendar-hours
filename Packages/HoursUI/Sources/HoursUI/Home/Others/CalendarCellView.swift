import HoursScreen
import SwiftUI

/// A place of the list of all calendars or of a sheet: a dot, a name and the hours at its end.
struct CalendarCellView: View {
    private static let gap = 8.0

    /// What stands there.
    let content: CalendarCell.Content
    /// Whether it stands on a sheet, which draws the hairlines above all of its places and has a
    /// line below the name of the calendar that is open.
    let isOnSheet: Bool
    /// The room for the dot, or nil on a sheet, whose calendars have none.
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
                .opacity(isOnSheet ? 0 : 1)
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
            .modifier(WholeName(name: figure.name))
            .modifier(LineBelow(isSeen: isOnSheet && figure.isOpen))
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
