import HoursScreen
import SwiftUI

/// The week in the list: its hours, its days on site and what is open of both.
struct WeekGroup: View {
    /// What the week says.
    let week: WeekPage
    /// The day whose events are on show, or nil.
    let shownDay: DayPage?
    /// The days behind the rate that is open.
    let attendance: [AttendanceDay]
    /// Does what a tap asks for.
    let take: (Tap) -> Void

    var body: some View {
        ListButton(
            spoken: week.hours.spoken,
            state: .of(isOpen: week.hours.isOpen),
            step: week.hours.step,
            take: take,
        ) {
            VStack(alignment: .leading, spacing: ListDesign.gap) {
                Text(verbatim: week.name.title).listText(.body, .semibold, .ink)
                if let dates = week.name.dates {
                    Text(verbatim: dates).listText(.body, .regular, .soft)
                }
                HoursLines(
                    hours: week.hours,
                    style: .largeTitle,
                    weight: .medium,
                    isQuiet: week.hours.isZero || week.hours.actual.content == nil,
                )
                if let difference = week.difference.content {
                    Text(verbatim: difference.text).listText(.body, .regular, .soft)
                }
            }
        }
        if week.hours.isOpen {
            DayRows(days: week.days.content ?? [], shownDay: shownDay, take: take)
        }
        RateLines(
            title: week.rateTitle,
            onSite: week.onSite,
            style: .largeTitle,
            weight: .medium,
            take: take,
        )
        if week.onSite?.rate.isOpen == true {
            AttendanceRows(days: attendance, take: take)
        }
        NoteLines(note: week.note)
    }
}
