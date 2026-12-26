import HoursScreen
import SwiftUI

/// The days of an open week in the list, each with its events once it is open itself.
struct DayRows: View {
    /// The days.
    let days: [DayRow]
    /// The day whose events are on show, or nil.
    let shownDay: DayPage?
    /// Does what a tap asks for.
    let take: (Tap) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(days) { day in
                ListButton(
                    spoken: day.spoken,
                    state: .of(isOpen: day.isOpen),
                    step: day.step,
                    take: take,
                ) {
                    ListRow(
                        name: "\(day.weekday) \(day.number)",
                        nameTone: .soft,
                        detail: nil,
                        value: day.hours.content ?? day.dayOff?.title ?? day.noEvents,
                        tone: day.hours.content == nil ? .soft : .ink,
                        isStrong: day.isToday,
                    )
                }
                if day.isOpen, let shownDay {
                    EventRows(events: shownDay.events.content ?? [])
                }
            }
        }
        .padding(.leading, ListDesign.inset)
    }
}
