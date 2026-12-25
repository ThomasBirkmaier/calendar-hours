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
    @Environment(\.signScale)
    private var scale

    private var color: Color? {
        guard case .device(let id) = calendar else { return nil }
        return colors[id].map(Color.init(cgColor:))
    }

    var body: some View {
        ZStack {
            if let color {
                Circle().fill(color)
            } else {
                Circle().strokeBorder(palette.color(of: .home), lineWidth: LineWidth.plain)
            }
        }
        .frame(width: ChoiceDesign.Dot.size * scale, height: ChoiceDesign.Dot.size * scale)
        .padding(.leading, ChoiceDesign.Dot.left)
        .padding(.trailing, ChoiceDesign.Dot.right)
    }
}
