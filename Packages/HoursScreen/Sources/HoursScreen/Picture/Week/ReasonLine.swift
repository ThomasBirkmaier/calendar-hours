import HoursCore

/// The reasons for days off side by side, each as near to its dots as the others allow.
struct ReasonLine {
    /// Which of the lines from the one with all reasons to the one with the first alone it is.
    let index: Int
    /// The left edge and the width of each reason and then of the number of the others.
    let texts: [(left: Double, width: Double)]

    /// Creates the first line that fits, or the last one with less room for its reason.
    ///
    /// There is at least one line, and each has fewer reasons than the one before it. The dots are
    /// those of the days from Monday to Sunday.
    init(
        _ lines: [WeekPage.DaysOffLine],
        below dots: [Double?],
        in space: WeekSpace,
        _ ruler: Ruler,
    ) {
        // While the days on site open, it goes away without finding another line on the way.
        let room = space.columns.left...space.end
        let gap = Design.DayLine.noteGap * space.text
        let widths = lines.map { line in
            (line.daysOff.map(\.reason.title) + [line.rest?.text].compactMap(\.self))
                .map { ruler.measured($0, Design.Text.note).width }
        }
        let needs = widths.map { $0.reduce(-gap) { $0 + $1 + gap } }
        index = needs.firstIndex { $0 <= room.length } ?? lines.count - 1
        // What still has to find room on the right of each text.
        var need = min(needs[index], room.length)
        let excess = needs[index] - need
        var start = room.lowerBound
        let days = lines[index].daysOff
        texts = widths[index].enumerated()
            .map { number, whole in
                let width = number == 0 ? whole - excess : whole
                let wish =
                    number < days.count ? Self.wish(days[number], below: dots, width) : start
                let left = min(max(wish, start), room.upperBound - need)
                start = left + width + gap
                need -= width + gap
                return (left, width)
            }
    }

    /// Returns where a reason would begin if it stood alone: in the middle below its first dot, or
    /// at this dot when it has many of them.
    private static func wish(
        _ reason: WeekPage.DaysOff,
        below dots: [Double?],
        _ width: Double,
    ) -> Double {
        let dot = reason.weekdays.compactMap { dots[$0.rawValue] }.reduce(.infinity, min)
        let isLong = reason.weekdays.count >= Design.DayLine.manyDays
        return dot - (isLong ? Design.DayLine.dot : width.half)
    }
}
