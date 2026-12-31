import HoursScreen
import SwiftUI

/// The dot in front of a name in the list of the calendars: in the colour of a calendar, or in ink
/// for the work, whose blocks on the strip are ink as well.
struct TitleDot: View {
    /// Whose titles the name opens.
    let source: TitleSource
    /// Its width and its height, in points.
    let size: Double
    @Environment(\.palette)
    private var palette

    var body: some View {
        switch source {
        case .work: Circle().fill(palette.color(of: .ink)).frame(width: size, height: size)
        case .calendar(let calendar): CalendarDot(calendar: .device(calendar), size: size)
        }
    }
}
