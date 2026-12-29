extension StripPicture {
    /// Returns some weeks with everything that hangs below them, in the glass or beside it.
    func weeks(
        _ numbers: ClosedRange<Int>,
        on scale: StripScale,
        isOnGlass: Bool,
        isBent: Bool,
    ) -> [Mark] {
        // The line of the columns lies in front, so the space of the days does not cut it open.
        work(in: numbers, on: scale, isOnGlass: isOnGlass, isBent: isBent)
            + calendars(in: numbers, on: scale, isOnGlass: isOnGlass)
            + [hairline(at: scale.base, on: scale)] + TickPicture(scale: scale).marks(of: numbers)
    }

    /// Returns the days of some weeks and their target, or nothing while a calendar has the strip.
    private func work(
        in numbers: ClosedRange<Int>,
        on scale: StripScale,
        isOnGlass: Bool,
        isBent: Bool,
    ) -> [Mark] {
        let seen = 1 - scale.pose.calendar
        guard seen > 0 else { return [] }
        let target = TargetPicture(
            columns: columns(in: scale.pose),
            scale: scale,
            isBent: isBent,
        )
        let daysOff = DaysOffPicture(columns: columns(in: scale.pose), scale: scale, light: light)
        return zip(numbers, pictures(of: numbers, on: scale, isOnGlass: isOnGlass))
            .flatMap { number, pictures in
                let part = seen * scale.visibility(of: number)
                let layers = pictures.map(TargetPicture.Layer.init)
                let days = layers.flatMap(\.days).lit(by: light, as: .home)
                return target.marks(of: number, behind: layers, seen: part)
                    .lit(by: light, as: .target)
                    + (days + daysOff.marks(of: number)).map { $0.faded(to: part) }
            }
    }

    /// Returns the hours of one calendar in some weeks, or nothing while the work has the strip.
    private func calendars(
        in numbers: ClosedRange<Int>,
        on scale: StripScale,
        isOnGlass: Bool,
    ) -> [Mark] {
        guard scale.pose.calendar > 0 else { return [] }
        let nearness = Nearness(on: scale, isOnGlass: isOnGlass, pointed: pointer.parts)
        let picture = CalendarPicture(weeks: hours(in: scale.pose), scale: scale)
        return numbers.compactMap { number in
            picture.block(of: number, nearness)?.faded(to: scale.visibility(of: number))
        }
    }

    /// Returns the pictures of each of some weeks, what lies behind first, or none for one that has
    /// not been read.
    private func pictures(
        of weeks: ClosedRange<Int>,
        on scale: StripScale,
        isOnGlass: Bool,
    ) -> [[ColumnPicture]] {
        let nearness = Nearness(on: scale, isOnGlass: isOnGlass, pointed: pointer.parts)
        let columns = columns(in: scale.pose)
        return weeks.map { number in
            columns.layers(of: number)
                .map { column, seen in
                    ColumnPicture(
                        column: column,
                        number: number,
                        scale: scale,
                        nearness: nearness,
                        seen: seen,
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

    /// Returns the end of the index line in a year of a wide window: along the top of the strip to
    /// the glass, which there has left the place where the line comes down.
    func index(on scale: StripScale) -> Mark {
        let top = scale.frame.top
        let line = Mark.Line(
            start: Spot(left: scale.space.cursor, top: top),
            end: Spot(left: scale.cursor, top: top),
            width: Design.Line.hair,
        )
        return Mark(form: .line(line), tone: .edge, opacity: scale.year * scale.space.wide)
    }

    /// Returns the dates and hours in the weeks and below them that the glass meets, or all others.
    ///
    /// Each text belongs to one of both as a whole, so the edge of the glass cuts none.
    func labels(on scale: StripScale, isOnGlass: Bool) -> [Mark] {
        let shape = RunnerShape(on: scale)
        // The room of a text can reach into the weeks beside its own.
        let near = scale.weeks(in: shape.box.grown(by: scale.width, atEnds: 0))
        let weeks = isOnGlass ? near : scale.visible
        let said = texts(in: scale.pose)
        let grid = GridLabels(
            scale: scale,
            shape: shape,
            texts: said,
            today: today,
            pointed: pointer.parts,
        )
        let below = WeekLabels(scale: scale, texts: said, present: present, pointed: pointer.parts)
        // Where a column gives way to another one, the dates stand only on the one in front that
        // is whole. So none stands there twice, and none is seen as both change.
        let days = pictures(of: weeks, on: scale, isOnGlass: false)
            .compactMap { layers in layers.last { $0.seen == 1 } }
        return (grid.dates(in: days) + below.marks(of: weeks))
            .filter { mark in
                if case .label(let label) = mark.form, shape.share(of: label.room) > 0 {
                    isOnGlass
                } else {
                    !isOnGlass
                }
            }
            .lit(by: light, as: .scale)
    }
}
