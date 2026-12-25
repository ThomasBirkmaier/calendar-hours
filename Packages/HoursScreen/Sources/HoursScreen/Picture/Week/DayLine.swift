/// The line of the week: its days side by side, its target, and the days off behind both.
///
/// Beside days on site all weeks have the same scale, that of the strip. Without them each week has
/// its own, so that the target of a full week stands above those of the month and of the year.
struct DayLine {
    /// How wide an hour is.
    let hour: Double
    /// The days from Monday to Sunday, each with the gap to the next one.
    let days: [ClosedRange<Double>]
    /// Where the hours begin.
    private let start: Double
    /// Where the hours end.
    let end: Double
    /// Where the target is, or the start of the line when there is none.
    let target: Double

    /// Where the hours and the target end, behind which the days off stand.
    private var foot: Double { max(end, target) }

    /// Creates the line.
    ///
    /// - Parameters:
    ///   - days: The hours of the days, and how far each has any, from 0 to 1.
    ///   - target: The target hours, or 0 without one.
    ///   - columns: The columns, the first of which holds the line.
    ///   - most: The hours of the longest week on the strip.
    ///   - room: For how much it has room without days on site.
    init(
        _ days: [(hours: Double, presence: Double)],
        target: Double,
        in columns: Columns,
        most: Double,
        room: LineRoom,
    ) {
        let sum = days.reduce(0) { $0 + $1.hours }
        // Right after a reading the strip is still on its way to the hours of a longer week.
        let onStrip = max(most, target, sum) + Design.Strip.spareHours
        let line = columns.hours - columns.left
        let width = room.hour(on: line, for: sum, beside: most + Design.Strip.spareHours)
            .mixed(with: line / onStrip, columns.onSite)
        var place = columns.left
        hour = width
        start = place
        self.target = place + target * width
        self.days = days.map { day in
            let least = (Design.DayLine.least + Design.DayLine.gap) * day.presence
            let block = place...(place + max(day.hours * width, least))
            place = block.upperBound
            return block
        }
        end = place
    }

    /// Returns up to where the hours are there when only a part of them is.
    func end(filled part: Double) -> Double { start.mixed(with: end, part) }

    /// Returns where something stands that many hours behind everything else.
    func place(behind hours: Double) -> Double { foot + hours * hour }

    /// Returns how many hours are free between everything and the end of the column.
    func room(until end: Double) -> Double { max(end - foot, 0) / hour }
}

extension DayLine {
    /// Creates the line of a week as the strip shows its hours.
    init(of column: WeekColumn, to target: Double?, in columns: Columns, _ most: Double) {
        self.init(
            column.days.map { ($0.hours, $0.look.inColumn) },
            target: target ?? 0,
            in: columns,
            most: most,
            room: column.room,
        )
    }

    /// Creates the line of a week at rest.
    init(of step: WeekSteps.Step, in columns: Columns) {
        self.init(of: step.column, to: step.goal, in: columns, step.most)
    }
}
