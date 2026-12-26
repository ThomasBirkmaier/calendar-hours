import HoursScreen
import SwiftUI

/// A dot in the colour that a calendar has on the device, or an empty ring for a missing one.
struct CalendarDot: View {
    /// What tells the calendar from all others.
    let calendar: CalendarChoice.Identity
    @Environment(\.calendarColors)
    private var colors
    @Environment(\.palette)
    private var palette
    @Environment(\.displayScale)
    private var density
    @Environment(\.signScale)
    private var scale

    var body: some View {
        ZStack {
            switch calendar {
            case .device(let id):
                // A ring would say that the calendar is missing, so its place stays empty until its
                // colour is known.
                if let color = colors[id] { dot(in: Color(cgColor: color)) }
            case .missing:
                Circle().strokeBorder(palette.color(of: .home), lineWidth: LineWidth.plain)
            case .noCalendar: EmptyView()
            }
        }
        .frame(width: ChoiceDesign.Dot.size * scale, height: ChoiceDesign.Dot.size * scale)
        .padding(.leading, ChoiceDesign.Dot.left)
        .padding(.trailing, ChoiceDesign.Dot.right)
    }

    private func dot(in color: Color) -> some View {
        Circle()
            .fill(color)
            .overlay {
                Circle()
                    .strokeBorder(
                        palette.rim,
                        lineWidth: PixelGrid(density: density).width(palette.rimWidth),
                    )
            }
    }
}
