import HoursScreen
import SwiftUI

/// The weekday, the date and the hours of a day in the opened week.
struct DayTexts: View {
    /// What the row says.
    let day: DayRow
    /// Where it lies.
    let place: DayPlace

    var body: some View {
        AnchoredText(text: day.weekday, anchor: place.weekday, width: nil)
        AnchoredText(text: day.number, anchor: place.number, width: nil)
        AnchoredText(text: day.hours.text ?? "", anchor: place.hours, width: nil)
    }
}
