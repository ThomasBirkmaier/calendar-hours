import HoursScreen
import SwiftUI

/// The events of an open calendar in the list, day by day.
struct CalendarRows: View {
    /// What the calendar holds.
    let page: OtherCalendarPage

    var body: some View {
        VStack(alignment: .leading, spacing: ListDesign.gap) {
            ForEach(page.days.content ?? []) { day in
                Text(verbatim: day.name).listText(.footnote, .semibold, .soft)
                EventRows(events: day.events)
            }
            if let noEvents = page.noEvents {
                Text(verbatim: noEvents).listText(.subheadline, .regular, .soft)
            }
        }
        .padding(.leading, ListDesign.inset)
    }
}
