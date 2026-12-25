import HoursCore
import HoursScreen

/// Where the list of the events of a calendar begins, and which of them are seen then.
///
/// A list that has room as a whole always begins with its first day. A longer one begins with the
/// week that is read, or a little earlier when its last days would leave room below them.
struct EventsPlan: Equatable {
    /// The day at the top, or nil without events.
    let first: Day?
    /// How many lines the rows have, from this day on and as far as they can be seen.
    let counts: [Int]
    /// The number of the first row of each of these days, counted from 0.
    let rows: [Day: Int]
    /// How many lines the name above the list has, or 0 when it stands in the line.
    let name: Int
    /// What stays free below the last day, so that the list can begin with any other one.
    let rest: Double
}

extension EventsPlan {
    /// Makes the plan for events.
    ///
    /// - Parameters:
    ///   - events: The events.
    ///   - text: How much larger than by default the device shows text.
    ///   - widths: Measures the texts.
    @MainActor
    init(for events: OpenEvents, text: Double, _ widths: TextWidths) {
        let (grid, days) = (events.grid, events.page.days.content ?? [])
        let size = HomeDesign.Size.small * text
        let lines = { (day: CalendarDay) in
            day.events.map { EventShape(of: $0, in: grid, text: text, widths).lines }
        }
        name = events.name.map { widths.lines(of: $0, size: size, in: grid.space.width) } ?? 0
        let room = grid.space.height - (grid.list(of: [], below: name).top - grid.space.top)
        let last = Self.fitting(days.reversed(), into: room, grid, lines)
        // Not even the last day may have room as a whole. Then nothing stays free below it.
        rest = last.days.isEmpty ? 0 : max(room - last.height, 0)
        let earliest = last.days.last ?? days.last?.id
        first = [events.page.first, earliest].compactMap(\.self).min()
        let seen = days.drop { [first] in $0.id != first }
        // The words for no events have a row as well.
        var (counts, rows) = (events.page.noEvents == nil ? [] : [1], [Day: Int]())
        for day in seen where grid.height(of: counts) <= room {
            rows[day.id] = counts.count
            counts += lines(day)
        }
        (self.counts, self.rows) = (counts, rows)
    }

    /// Returns those of the days that have room together, from the first one on, and their height.
    private static func fitting(
        _ days: some Sequence<CalendarDay>,
        into room: Double,
        _ grid: EventGrid,
        _ lines: (CalendarDay) -> [Int],
    ) -> (days: [Day], height: Double) {
        var fitting = (days: [Day](), height: 0.0)
        for day in days {
            let height = fitting.height + grid.height(of: lines(day))
            guard height <= room else { break }
            fitting = (fitting.days + [day.id], height)
        }
        return fitting
    }
}
