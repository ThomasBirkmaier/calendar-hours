import HoursScreen
import SwiftUI

/// The work and all other calendars in the list, each with its titles once it is open.
struct OthersGroup: View {
    /// The calendars, and the word for the work while it stands in front of them.
    let others: OtherCalendars
    /// What is open, which can be one of them or the work.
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
        if let work = others.work {
            ListButton(
                spoken: work.spoken,
                state: .of(isOpen: work.isOpen),
                step: work.step,
                take: take,
            ) {
                ListRow(
                    name: work.text,
                    nameTone: .ink,
                    detail: nil,
                    value: nil,
                    tone: .ink,
                    isStrong: work.isOpen,
                )
            }
            if work.isOpen { titles }
        }
        ForEach(others.all) { calendar in
            ListButton(
                spoken: calendar.spoken,
                state: .of(isOpen: calendar.isOpen),
                step: calendar.step,
                take: take,
            ) {
                ListRow(
                    name: calendar.name,
                    nameTone: .soft,
                    detail: nil,
                    value: calendar.hours.text,
                    tone: calendar.hours.content == nil ? .soft : .ink,
                    isStrong: calendar.isOpen,
                )
            }
            if calendar.isOpen { titles }
        }
    }

    @ViewBuilder
    private var titles: some View {
        if let page { CalendarRows(page: page, take: take) }
    }
}
