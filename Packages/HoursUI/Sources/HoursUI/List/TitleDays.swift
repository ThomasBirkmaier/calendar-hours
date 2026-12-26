import HoursScreen
import SwiftUI

/// The events of an open title in the list, day by day.
struct TitleDays: View {
    /// The days.
    let days: [CalendarDay]

    var body: some View {
        VStack(alignment: .leading, spacing: ListDesign.gap) {
            ForEach(days) { day in
                Text(verbatim: day.name).listText(.footnote, .semibold, .soft)
                VStack(alignment: .leading, spacing: ListDesign.air) {
                    ForEach(day.events) { event in
                        Text(verbatim: event.times)
                            .listText(.subheadline, .regular, .soft)
                            .accessibilityLabel(Text(verbatim: event.spoken))
                    }
                }
                .padding(.leading, ListDesign.inset)
                .padding(.vertical, ListDesign.air)
            }
        }
        .padding(.leading, ListDesign.inset)
    }
}
