import HoursCore

@testable import HoursScreen

/// What a person sees of a day in the week above the strip.
struct StandingRow {
    /// The texts of the day.
    let texts: DayRow
    /// What the picture writes in the row, from the top left to the bottom right.
    let names: [String]
    /// The times and the name of the event of this day that is read, before them the calendar.
    let read: [String]
}

extension Scenario {
    /// Returns what is seen of the days of the week in a window once the person has done some steps
    /// and everything rests, or nothing where no days stand.
    func standingRows(in room: Room, after steps: [Step] = []) -> [Weekday: StandingRow] {
        let screen = screen(in: room, after: steps)
        let reading = screen.place.event.map { EventReading($0, seen: 1) }
        let drawing = drawings(in: room, reading: reading)(
            screen.pose(at: screen.restsFrom(at: start))
        )
        let line = drawing.marks.filter { $0.tone == .ink }.compactMap(\.label)
        let top = drawing.rows.first?.box.top ?? 0
        let rows = zip(drawing.rows, rows(in: room, after: steps))
            .map { place, texts in
                let names = drawing.marks.compactMap(\.label)
                    .filter { place.box.top...place.box.bottom ~= $0.foot }
                let read = screen.place.event?.day == place.id ? line.filter { $0.foot < top } : []
                return (
                    place.id.weekday,
                    StandingRow(
                        texts: texts,
                        names: names.flatMap(\.texts),
                        read: read.flatMap(\.texts),
                    ),
                )
            }
        return Dictionary(uniqueKeysWithValues: rows)
    }
}
