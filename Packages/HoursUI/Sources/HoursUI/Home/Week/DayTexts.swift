import HoursScreen
import SwiftUI

/// The weekday, the date and the hours of a day in the opened week.
struct DayTexts: View {
    /// What the row says.
    let day: DayRow
    /// Where it lies.
    let place: DayPlace
    @Environment(\.light)
    private var light

    var body: some View {
        AnchoredText(text: day.weekday, anchor: place.weekday, width: nil)
            .opacity(light[.names])
        AnchoredText(text: day.number, anchor: place.number, width: nil)
            .opacity(light.strength(of: .names, place.number.tone))
        AnchoredText(text: day.text ?? "", anchor: place.hours, width: nil)
            .opacity(light[.hours])
    }
}
