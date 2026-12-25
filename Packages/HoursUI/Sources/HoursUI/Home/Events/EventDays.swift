import HoursScreen
import SwiftUI

/// The events of an other calendar in a period, day by day, or the words for none.
struct EventDays: View {
    /// The events.
    let events: OpenEvents
    /// Which of them are seen at rest.
    let plan: EventsPlan
    /// Where everything stands.
    let measures: HomeMeasures
    /// Measures the texts.
    let widths: TextWidths

    private var grid: EventGrid { events.grid }

    var body: some View {
        ForEach(events.page.days.content ?? []) { day in
            let texts = day.events
            VStack(spacing: 0) {
                ForEach(texts) { event in
                    let strength = strength(of: event, on: day)
                    EventRow(day: day, event: event, shape: shape(of: event), grid: grid)
                        .modifier(EventFall(strength: strength))
                }
            }
            .overlay(alignment: .top) {
                ListLine()
                    .modifier(EventColumn(space: grid.space))
                    .opacity(texts.first.map { strength(of: $0, on: day) } ?? 0)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: day.spoken))
            .accessibilityAddTraits(.isStaticText)
        }
        if let noEvents = events.page.noEvents {
            Board {
                Text(verbatim: noEvents)
                    .lettering(HomeDesign.Size.small, .regular, .soft)
                    .stands(
                        TextPlace(
                            foot: grid.foot(text: measures.text),
                            left: grid.space.left,
                            right: grid.space.left + grid.space.width,
                            lean: .part(0),
                        )
                    )
            }
            .frame(height: grid.row)
            .modifier(EventFall(strength: measures.strengthOfEvent(0)))
        }
    }

    private func shape(of event: EventText) -> EventShape {
        EventShape(of: event, in: grid, text: measures.text, widths)
    }

    /// Returns how much is seen of an event while the rows come one after another.
    private func strength(of event: EventText, on day: CalendarDay) -> Double {
        let row = plan.rows[day.id].map { $0 + event.id } ?? EventDesign.lastApart
        return measures.strengthOfEvent(row)
    }
}
