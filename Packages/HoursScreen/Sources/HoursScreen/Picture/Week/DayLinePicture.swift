/// Draws what belongs to the line of the week beside its days: the rest up to the target, the
/// target itself, and today.
struct DayLinePicture {
    let week: WeekMix
    let line: DayLine
    let space: WeekSpace

    /// The thin rest from the hours to the target, or from the start when there are none yet.
    ///
    /// While the line fills at the start, it goes before the hours up to the target.
    private var rest: Mark {
        let hours = week.days.reduce(0) { $0 + $1.hours } * space.filling
        let end = line.end(filled: space.filling)
        let head = Design.DayLine.railHead.value(at: hours.clamped(to: 0...1))
        let form = Mark.Line(
            start: Spot(left: min(end + head, line.target), top: space.heights.line),
            end: Spot(left: line.target, top: space.heights.line),
            width: Design.Line.fine,
        )
        let seen = (line.target - end).part(of: Design.DayLine.railComes)
        let settled = space.filling.part(of: Design.WeekChange.settled)
        let isThere = week.targetSeen.mixed(with: week.restSeen, settled)
        return Mark(form: .line(form), tone: .rail, opacity: isThere * seen * space.beside)
    }

    /// The marks above and below the line at the target.
    private var notches: [Mark] {
        let away = space.line.half + Design.DayLine.notchAir
        return [-1.0, 1]
            .map { side in
                let start = space.heights.line + side * away
                let notch = Mark.Line(
                    start: Spot(left: line.target, top: start),
                    end: Spot(left: line.target, top: start + side * Design.DayLine.notch),
                    width: Design.Line.target,
                )
                return Mark(
                    form: .line(notch),
                    tone: .ink,
                    opacity: week.targetSeen * space.beside,
                )
            }
    }

    /// Returns the marks behind the days.
    func marks() -> [Mark] { [rest] + notches }

    /// Draws the line below today.
    ///
    /// It gets shorter instead of fading, because now has only one colour.
    ///
    /// - Parameters:
    ///   - block: The block of today.
    ///   - distance: How far the week is from the present one, in weeks.
    /// - Returns: The line, or nil when the day has no hours yet.
    func today(below block: ClosedRange<Double>, _ distance: Double) -> Mark? {
        let near = 1 - distance.part(of: Design.DayLine.todayGoes)
        let length = min(block.length, Design.DayLine.today) * near * space.rest
        guard length > 0 else { return nil }
        let top = space.heights.line + space.line.half + Design.DayLine.todayAir
        let form = Mark.Line(
            start: Spot(left: block.middle - length.half, top: top),
            end: Spot(left: block.middle + length.half, top: top),
            width: Design.Line.now,
        )
        return Mark(form: .line(form), tone: .now, opacity: 1)
    }
}
