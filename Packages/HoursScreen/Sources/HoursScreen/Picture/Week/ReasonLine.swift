import HoursCore

/// The reasons for days off side by side, each as near to its dots as the others allow.
struct ReasonLine {
    /// The left edge and the width of a text.
    typealias Text = (left: Double, width: Double)

    /// Which of the lines from the one with all reasons to the one with the first alone it is.
    let index: Int
    /// The places of its reasons and then of the number of the others.
    let texts: [Text]

    /// Creates one of the lines.
    init(
        _ index: Int,
        of lines: [WeekPage.DaysOffLine],
        below dots: DotsInLine,
        _ ruler: Ruler,
    ) {
        self.index = index
        texts = Self.texts(of: lines[index], below: dots.places, in: dots.room, ruler)
    }

    /// Returns the first line that fits and in which each reason stands below a day of its own, or
    /// the last one with less room for its reason.
    ///
    /// There is at least one line, and each has fewer reasons than the one before it. The dots are
    /// those of the days from Monday to Sunday.
    static func choice(
        of lines: [WeekPage.DaysOffLine],
        below dots: DotsInLine,
        _ ruler: Ruler,
    ) -> Int {
        let last = lines.count - 1
        return lines[..<last]
            .firstIndex { tells($0, below: dots.places, in: dots.room, ruler) } ?? last
    }

    /// Returns whether a line has room and none of its reasons could be read as that of a day with
    /// another one.
    private static func tells(
        _ line: WeekPage.DaysOffLine,
        below dots: [Double?],
        in room: ClosedRange<Double>,
        _ ruler: Ruler,
    ) -> Bool {
        guard widths(of: line, ruler).reduce(-gap(ruler), { $0 + $1 + gap(ruler) }) <= room.length
        else { return false }
        return zip(line.daysOff, texts(of: line, below: dots, in: room, ruler))
            .allSatisfy { reason, text in
                let place = text.left...(text.left + text.width)
                let days = reason.weekdays.map(\.rawValue)
                let others = dots.indices.filter { !days.contains($0) }.compactMap { dots[$0] }
                // It may begin or end below the edge of its dot.
                let reach = place.length.half + Design.DayLine.dot
                return !others.contains(where: place.contains)
                    && days.compactMap { dots[$0] }.contains { abs($0 - place.middle) <= reach }
            }
    }

    /// Returns the places of the texts of a line, of which the first one is cut when the line is
    /// too long.
    private static func texts(
        of line: WeekPage.DaysOffLine,
        below dots: [Double?],
        in room: ClosedRange<Double>,
        _ ruler: Ruler,
    ) -> [Text] {
        let (widths, gap) = (widths(of: line, ruler), gap(ruler))
        let whole = widths.reduce(-gap) { $0 + $1 + gap }
        // What still has to find room on the right of each text.
        var need = min(whole, room.length)
        let excess = whole - need
        var start = room.lowerBound
        return widths.enumerated()
            .map { number, whole in
                let width = number == 0 ? whole - excess : whole
                let wish =
                    number < line.daysOff.count
                    ? wish(line.daysOff[number], below: dots, width) : start
                let left = min(max(wish, start), room.upperBound - need)
                start = left + width + gap
                need -= width + gap
                return (left, width)
            }
    }

    private static func widths(of line: WeekPage.DaysOffLine, _ ruler: Ruler) -> [Double] {
        (line.daysOff.map(\.reason.title) + [line.rest?.text].compactMap(\.self))
            .map { ruler.measured($0, Design.Text.note).width }
    }

    private static func gap(_ ruler: Ruler) -> Double { Design.DayLine.noteGap * ruler.text }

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
