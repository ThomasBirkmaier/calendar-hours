import HoursCore

extension StripPicture {
    /// Returns some weeks with everything that hangs below them, in the glass or beside it.
    func weeks(_ numbers: ClosedRange<Int>, on scale: StripScale, isOnGlass: Bool) -> [Mark] {
        let nearness = Nearness(scale.pose, isOnGlass: isOnGlass)
        let target = TargetPicture(columns: columns, scale: scale)
        let days = numbers.flatMap { number -> [Mark] in
            guard let column = columns[number] else { return [] }
            let part = scale.visibility(of: number)
            let picture = ColumnPicture(
                column: column,
                number: number,
                scale: scale,
                nearness: nearness,
            )
            return (picture.marks() + target.marks(of: number)).map { $0.faded(to: part) }
        }
        // The line of the columns lies in front, so that no target cuts it open.
        return days + [hairline(at: scale.base, on: scale)]
            + TickPicture(scale: scale).marks(of: numbers)
    }

    /// Returns a fine line over the whole width of the strip.
    func hairline(at level: Double, on scale: StripScale) -> Mark {
        let line = Mark.Line(
            start: Spot(left: scale.frame.left, top: level),
            end: Spot(left: scale.frame.right, top: level),
            width: Design.Line.hair,
        )
        return Mark(form: .line(line), tone: .line, opacity: 1)
    }

    /// Returns what stands below some weeks, in the glass or beside it.
    func labels(of weeks: ClosedRange<Int>, on scale: StripScale, isOnGlass: Bool) -> [Mark] {
        WeekLabels(scale: scale, texts: texts, present: present, isOnGlass: isOnGlass)
            .marks(of: weeks)
    }
}
