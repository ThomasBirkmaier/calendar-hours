import HoursScreen
import SwiftUI

/// All other calendars in the list, each with its events once it is open.
struct OthersGroup: View {
    /// The calendars.
    let others: OtherCalendars
    /// What is open, which can be one of them.
    let opened: OpenedPage?
    /// Does what a tap asks for.
    let take: (Tap) -> Void

    private var page: OtherCalendarPage? {
        if case .calendar(let page) = opened { page } else { nil }
    }

    var body: some View {
        Text(verbatim: others.name.title)
            .listText(.subheadline, .regular, .soft)
            .padding(.top, ListDesign.air)
        ForEach(others.all) { calendar in
            ListButton(
                spoken: calendar.spoken,
                state: .of(isOpen: calendar.isOpen),
                step: calendar.step,
                take: take,
            ) {
                ListRow(
                    name: calendar.name,
                    value: calendar.hours.text,
                    tone: calendar.hours.content == nil ? .soft : .ink,
                    isStrong: calendar.isOpen,
                )
            }
            if calendar.isOpen, let page {
                CalendarRows(page: page)
            }
        }
    }
}
