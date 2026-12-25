import HoursCore

extension StripPicture {
    /// Returns some weeks with everything that hangs below them, in the glass or beside it.
    func weeks(_ numbers: ClosedRange<Int>, on scale: StripScale, isOnGlass: Bool) -> [Mark] {
        // The line of the columns lies in front, so that no target cuts it open.
        work(in: numbers, on: scale, isOnGlass: isOnGlass)
            + calendars(in: numbers, on: scale, isOnGlass: isOnGlass)
            + [hairline(at: scale.base, on: scale)] + TickPicture(scale: scale).marks(of: numbers)
    }

    /// Returns the days of some weeks and their target, or nothing while a calendar has the strip.
    private func work(
        in numbers: ClosedRange<Int>,
        on scale: StripScale,
        isOnGlass: Bool,
    ) -> [Mark] {
        let seen = 1 - scale.pose.calendar
        guard seen > 0 else { return [] }
        let target = TargetPicture(columns: columns, scale: scale)
        return pictures(of: numbers, on: scale, isOnGlass: isOnGlass)
            .flatMap { week in
                let part = seen * scale.visibility(of: week.number)
                return (week.marks() + target.marks(of: week.number)).map { $0.faded(to: part) }
            }
    }

    /// Returns the hours of one calendar in some weeks, or nothing while the work has the strip.
    private func calendars(
        in numbers: ClosedRange<Int>,
        on scale: StripScale,
        isOnGlass: Bool,
    ) -> [Mark] {
        guard scale.pose.calendar > 0 else { return [] }
        let nearness = Nearness(scale.pose, isOnGlass: isOnGlass)
        let picture = CalendarPicture(weeks: calendars, scale: scale)
        return numbers.compactMap { number in
            picture.block(of: number, nearness)?.faded(to: scale.visibility(of: number))
        }
    }

    /// Returns the pictures of all of some weeks that have been read.
    private func pictures(
        of weeks: ClosedRange<Int>,
        on scale: StripScale,
        isOnGlass: Bool,
    ) -> [ColumnPicture] {
        let nearness = Nearness(scale.pose, isOnGlass: isOnGlass)
        return weeks.compactMap { number in
            columns[number]
                .map { column in
                    ColumnPicture(
                        column: column,
                        number: number,
                        scale: scale,
                        nearness: nearness,
                    )
                }
        }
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

    /// Returns what is written in some weeks and below them, in the glass or beside it.
    func labels(of weeks: ClosedRange<Int>, on scale: StripScale, isOnGlass: Bool) -> [Mark] {
        let pictures = pictures(of: weeks, on: scale, isOnGlass: isOnGlass)
        return GridLabels(scale: scale, texts: texts, today: today).dates(in: pictures)
            + WeekLabels(scale: scale, texts: texts, present: present, isOnGlass: isOnGlass)
            .marks(of: weeks)
    }
}
