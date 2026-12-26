import HoursScreen
import SwiftUI

/// An event of the title that is open: its times, and in the first row of a day also the weekday
/// and the date.
struct EventRow: View {
    /// The day of the event.
    let day: CalendarDay
    /// The place of the event among those of the day, counted from 0.
    let place: Int
    /// Where the texts of all rows stand.
    let grid: EventGrid

    private var isFirst: Bool { place == 0 }
    private var times: String { day.events.dropFirst(place).first?.times ?? "" }

    var body: some View {
        Board {
            if isFirst {
                Text(verbatim: day.weekday)
                    .lettering(HomeDesign.Size.small, .regular, .soft)
                    .fixedSize()
                    .stands(stand(to: grid.dates, lean: 0))
                Text(verbatim: day.date)
                    .lettering(
                        HomeDesign.Size.small,
                        day.isToday ? .semibold : .regular,
                        day.isToday ? .now : .soft,
                    )
                    .fixedSize()
                    .stands(stand(to: grid.dates, lean: 1))
            }
            Text(verbatim: times)
                .lettering(HomeDesign.Size.small, .regular, .soft)
                .fixedSize()
                .stands(stand(to: grid.space.right, lean: 1))
        }
        .frame(height: grid.row)
        // The first row speaks for all of its day.
        .modifier(Spoken(words: day.spoken, state: nil, act: nil))
        .accessibilityHidden(!isFirst)
    }

    private func stand(to right: Double, lean: Double) -> TextPlace {
        TextPlace(foot: grid.foot, left: grid.space.left, right: right, lean: .part(lean))
    }
}
