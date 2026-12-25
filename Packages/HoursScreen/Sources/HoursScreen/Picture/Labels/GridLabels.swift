import HoursCore

/// Writes the date of each day into the grid of days.
struct GridLabels {
    private typealias Grid = Design.Grid

    let scale: StripScale
    let shape: RunnerShape
    let texts: StripTexts
    let today: Day
    /// How far a pointer reads weeks and days.
    var pointed: [Pointed: Double] = [:]

    /// Returns the dates in some weeks.
    func dates(in weeks: [ColumnPicture]) -> [Mark] {
        // The grid goes when a calendar takes the strip.
        let seen =
            (1 - scale.pose.calendar) * scale.share.part(of: Grid.datesCome)
            * scale.width.part(of: Grid.datesFit) * (1 - scale.datesGo)
        guard seen > 0 else { return [] }
        let glass = Nearness(on: scale, isOnGlass: true, pointed: pointed)
        return weeks.flatMap { week in
            let opacity = seen * scale.visibility(of: week.number)
            return dates(of: week, glass).map { $0.faded(to: opacity) }
        }
    }

    private func dates(of week: ColumnPicture, _ glass: Nearness) -> [Mark] {
        let blocks = week.blocks().filter { $0.entry.look.stays > 0 }
        let dated = week.column.days.filter { $0.look.dot * $0.look.dated > 0 }
        return blocks.flatMap { dates(on: $0, in: week, glass) }
            + dated.map { date(besideDotOf: $0, in: week) }
    }

    /// Returns the date of a day in the middle of its block, with which it moves and fades.
    ///
    /// While the day turns from home to on site its date is there twice, as the block is.
    private func dates(
        on block: DayBlock,
        in week: ColumnPicture,
        _ glass: Nearness,
    ) -> [Mark] {
        // A block that does not stay in the grid is still seen on its way there, but not its date.
        let opacity = min(block.opacity, block.entry.look.stays)
        return block.entry.forms.map { isFilled, part in
            date(on: block, isFilled: isFilled, in: week, glass).faded(to: opacity * part)
        }
    }

    /// Returns the date on a block that is full or outlined.
    ///
    /// The edge of the glass divides a block into two tones, but never its date. On an outlined one
    /// the date changes its tone as it goes into the glass. On a full one it has to stand out from
    /// both tones, so it is light as soon as the glass meets it. It changes at once, because
    /// every tone between dark and light is also that of the block.
    private func date(
        on block: DayBlock,
        isFilled: Bool,
        in week: ColumnPicture,
        _ glass: Nearness,
    ) -> Mark {
        let level = block.box.top + block.box.height.half
        let room = scale.room(at: level, from: week.middle - Grid.date.half, width: Grid.date)
        let label = label(of: block.entry, in: week, room, .center)
        let share = shape.share(of: room)
        let beside = week.nearness.day(block.entry.weekday, in: week.number)
        let within = glass.day(block.entry.weekday, in: week.number)
        guard isFilled else {
            return Mark(form: label, tone: .soft, opacity: 1)
                .turned(to: .ink, beside.mixed(with: within, share))
        }
        let near = share > 0 ? within : beside
        let tone = near > Grid.dateTurns ? Tone.siteText : .awayText
        return Mark(form: label, tone: tone, opacity: 1)
    }

    /// Returns the date of a day off that has work, which has a dot and no block.
    private func date(besideDotOf entry: WeekColumn.Entry, in week: ColumnPicture) -> Mark {
        let room = scale.room(
            at: scale.level(of: entry.weekday),
            from: week.middle - Grid.dotAside
                + scale.grown(Grid.dateBesideDot, over: Grid.dateGoesAside),
            width: Grid.roomBesideDot,
        )
        return Mark(
            form: label(of: entry, in: week, room, .leading),
            tone: .soft,
            opacity: entry.look.dot * entry.look.dated
                * scale.width.part(of: Grid.dateFitsBesideDot),
        )
    }

    private func label(
        of entry: WeekColumn.Entry,
        in week: ColumnPicture,
        _ room: Box,
        _ side: Label.Side,
    ) -> Mark.Form {
        let monday = Weeks.week(week.number).days.lowerBound
        let day = monday.advanced(by: entry.weekday.rawValue)
        let style = day == today ? Design.Label.today : Design.Label.plain
        return .label(Label(texts: [texts.number(of: day)], style, room: room, side))
    }
}
