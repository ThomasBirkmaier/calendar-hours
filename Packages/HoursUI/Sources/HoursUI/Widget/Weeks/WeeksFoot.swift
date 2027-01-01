import HoursScreen
import SwiftUI

/// The month and the year at the foot of the widget of seven weeks, one at each side.
struct WeeksFoot: View {
    private typealias Design = WeeksDesign.Foot

    /// The month and the year.
    let rows: [WidgetPage.Row]
    /// Where things stand.
    let measures: WidgetMeasures

    var body: some View {
        ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
            // The first one stands at the left margin and the last one at the right one.
            let lean = index == 0 ? 0.0 : 1
            Text(verbatim: row.nameWithRate)
                .lettering(Design.nameSize, .regular, .soft)
                .minimumScaleFactor(WidgetDesign.Small.least)
                .stands(place(Design.name, lean))
            HoursText(hours: row.hours, size: Design.hoursSize)
                .minimumScaleFactor(WidgetDesign.Small.least)
                .stands(place(Design.hours, lean))
        }
    }

    /// Returns the place of a text in its half of the widget.
    private func place(_ foot: Double, _ lean: Double) -> TextPlace {
        let width = (measures.right - measures.left - Design.gap).half
        let left = measures.left + (width + Design.gap) * lean
        return TextPlace(foot: foot, left: left, right: left + width, lean: .part(lean))
    }
}
