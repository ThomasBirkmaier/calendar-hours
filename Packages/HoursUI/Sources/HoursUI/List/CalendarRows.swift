import HoursScreen
import SwiftUI

/// The titles of an open calendar or of the work in the list, the open one with its events.
struct CalendarRows: View {
    /// What the calendar or the work holds.
    let page: OtherCalendarPage
    /// Does what a tap asks for.
    let take: (Tap) -> Void

    var body: some View {
        // A year can have hundreds of them.
        LazyVStack(alignment: .leading, spacing: 0) {
            ForEach(page.titles.content ?? []) { title in
                VStack(alignment: .leading, spacing: 0) {
                    head(of: title)
                    if title.isOpen { TitleDays(days: title.days) }
                }
            }
            if let noEvents = page.noEvents {
                Text(verbatim: noEvents).listText(.subheadline, .regular, .soft)
            }
        }
        .padding(.leading, ListDesign.inset)
    }

    /// Returns the row of a title, which is only a text when it is the only one.
    @ViewBuilder
    private func head(of title: TitleRow) -> some View {
        if let step = title.step {
            ListButton(
                spoken: title.spoken,
                state: .of(isOpen: title.isOpen),
                step: step,
                take: take,
            ) {
                row(of: title)
            }
        } else {
            row(of: title)
                .padding(.vertical, ListDesign.air)
                .modifier(Spoken(words: title.spoken, state: nil, act: nil))
        }
    }

    private func row(of title: TitleRow) -> some View {
        ListRow(
            name: title.name,
            nameTone: .ink,
            detail: title.day,
            value: title.hours,
            tone: .ink,
            isStrong: title.isOpen,
        )
    }
}
