import HoursScreen
import SwiftUI

/// Events in the list, each with its times.
struct EventRows: View {
    /// The events.
    let events: [EventText]

    var body: some View {
        VStack(alignment: .leading, spacing: ListDesign.air) {
            ForEach(events) { event in
                ListRow(
                    name: event.title,
                    nameTone: .soft,
                    detail: nil,
                    value: event.times,
                    tone: .soft,
                    isStrong: false,
                )
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(verbatim: event.spoken))
            }
        }
        .padding(.leading, ListDesign.inset)
        .padding(.vertical, ListDesign.air)
    }
}
