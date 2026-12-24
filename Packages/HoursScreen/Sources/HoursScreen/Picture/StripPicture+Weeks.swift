import HoursCore

extension StripPicture {
    /// Returns some weeks with everything that hangs below them, in the glass or beside it.
    func weeks(_ numbers: ClosedRange<Int>, on scale: StripScale, isOnGlass: Bool) -> [Mark] {
        let nearness = Nearness(scale.pose, isOnGlass: isOnGlass)
        let columns = columns(on: scale)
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

    /// Returns the dates and the names of the months beside the glass.
    ///
    /// The date of the present week has the colour of now only where it is clear of the glass, so
    /// that the edge of the glass cuts no date into two colours, and only while dates stand below
    /// the weeks, because a tick says the same in a month.
    func labels(on scale: StripScale) -> [Mark] {
        let isClear = abs(Double(present) - scale.pose.week) > Design.Nearness.clear
        let saysNow = isClear && scale.pose.unit == .week
        return scale.labels(dates, today: today)
            .map { $0.tone == .now && !saysNow ? $0.turned(to: .ink, 1) : $0 }
    }

    /// Returns the dates that are seen in a part of the glass, which ends above the names of the
    /// months.
    func dates(in box: Box, on scale: StripScale) -> [Mark] {
        scale.labels(dates, today: today)
            .compactMap { mark in
                if case .label(let label) = mark.form,
                    label.room.top < scale.base + Design.Label.height,
                    label.room.left < box.right, label.room.right > box.left
                {
                    mark.turned(to: .ink, 1)
                } else {
                    nil
                }
            }
    }
}
