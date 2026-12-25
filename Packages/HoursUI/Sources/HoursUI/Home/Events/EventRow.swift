import HoursScreen
import SwiftUI

/// An event of an other calendar, and in the first row of a day also the weekday and the date.
struct EventRow: View {
    /// The day of the event.
    let day: CalendarDay
    /// The event.
    let event: EventText
    /// How the title and the times share the row.
    let shape: EventShape
    /// Where the texts of all events stand.
    let grid: EventGrid

    private var right: Double { grid.space.right }
    private var lastFoot: Double { grid.foot + Double(shape.lines - 1) * grid.line }

    var body: some View {
        Board {
            if event.id == 0 { date }
            Text(verbatim: event.title)
                .modifier(
                    WrappedLettering(size: HomeDesign.Size.small, tone: .ink, line: grid.line)
                )
                .stands(
                    place(from: grid.titles, to: grid.titles + shape.title, grid.foot, lean: 0)
                )
            Text(verbatim: event.times)
                .lettering(HomeDesign.Size.small, .regular, .soft)
                .fixedSize()
                .stands(
                    shape.hasTimesBelow
                        ? place(from: grid.titles, to: right, lastFoot, lean: 0)
                        : place(from: grid.titles, to: right, grid.foot, lean: 1)
                )
        }
        .frame(height: grid.height(ofRow: shape.lines))
    }

    @ViewBuilder
    private var date: some View {
        Text(verbatim: day.weekday)
            .lettering(HomeDesign.Size.small, day.isToday ? .bold : .medium, .ink)
            .fixedSize()
            .stands(place(from: grid.space.left, to: grid.dates, grid.foot, lean: 0))
        Text(verbatim: day.date)
            .lettering(
                HomeDesign.Size.small,
                day.isToday ? .semibold : .regular,
                day.isToday ? .now : .soft,
            )
            .fixedSize()
            .stands(place(from: grid.space.left, to: grid.dates, grid.foot, lean: 1))
    }

    private func place(
        from left: Double,
        to right: Double,
        _ foot: Double,
        lean: Double,
    ) -> TextPlace {
        TextPlace(foot: foot, left: left, right: right, lean: .part(lean))
    }
}
