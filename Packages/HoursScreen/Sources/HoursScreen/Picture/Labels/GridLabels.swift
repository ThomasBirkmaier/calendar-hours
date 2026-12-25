import HoursCore

/// Writes the texts of the grid of days: the letters of the weekdays at the edge of the screen and
/// the date of each day.
struct GridLabels {
    private typealias Grid = Design.Grid

    let scale: StripScale
    let texts: StripTexts
    let today: Day

    /// How much of the grid is there, because it goes when a calendar takes the strip.
    private var part: Double { 1 - scale.pose.calendar }

    /// The first letters of the weekdays on the middles of their rows.
    ///
    /// The strip fades away before it reaches them.
    var letters: [Mark] {
        let seen = part * scale.share.part(of: Grid.lettersCome)
        guard seen > 0 else { return [] }
        let inYear = Grid.lettersInYear.value(at: Design.Strip.growth(scale.frame.width))
        let middle = Grid.letters.mixed(with: inYear, scale.year)
        return Weekday.allCases.filter(\.isWorkingDay)
            .map { weekday in
                let level = scale.level(of: weekday)
                let room = room(from: scale.frame.left, width: middle + middle, on: level)
                let label = Label(texts: [weekday.letter], Design.Label.plain, room: room, .center)
                return Mark(form: .label(label), tone: .soft, opacity: seen)
            }
    }

    /// Returns the dates in some weeks.
    func dates(in weeks: [ColumnPicture]) -> [Mark] {
        let seen = part * scale.share.part(of: Grid.datesCome) * scale.width.part(of: Grid.datesFit)
        guard seen > 0 else { return [] }
        return weeks.flatMap { week in
            let opacity = seen * scale.visibility(of: week.number)
            return dates(of: week).map { $0.faded(to: opacity) }
        }
    }

    private func dates(of week: ColumnPicture) -> [Mark] {
        week.blocks().filter(\.entry.isWorked).map { date(on: $0, in: week) }
            + week.column.days.filter(\.isOffWithWork).map { date(besideDotOf: $0, in: week) }
    }

    /// Returns the date of a day in the middle of its block, with which it moves and fades.
    ///
    /// On a day on site it has to stand out from the grey as well as from the full tone.
    private func date(on block: DayBlock, in week: ColumnPicture) -> Mark {
        let near = week.nearness.day(block.entry.weekday, in: week.number)
        let level = block.box.top + block.box.height.half
        let room = room(from: week.middle - Grid.date.half, width: Grid.date, on: level)
        let label = label(of: block.entry, in: week, room, .center)
        return block.entry.isOnSite
            ? Mark(form: label, tone: .awayText, opacity: block.mark.opacity)
                .turned(to: .siteText, near.part(of: Grid.dateTurns))
            : Mark(form: label, tone: .soft, opacity: block.mark.opacity).turned(to: .ink, near)
    }

    /// Returns the date of a day off that has work, which has a dot and no block.
    private func date(besideDotOf entry: WeekColumn.Entry, in week: ColumnPicture) -> Mark {
        let room = room(
            from: week.middle + Grid.dateBesideDot,
            width: Grid.roomBesideDot,
            on: scale.level(of: entry.weekday),
        )
        return Mark(form: label(of: entry, in: week, room, .leading), tone: .soft, opacity: 1)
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

    /// Returns the room of a text in the middle of a row.
    private func room(from left: Double, width: Double, on level: Double) -> Box {
        let height = Design.Label.height
        return Box(left: left, top: level - height.half, width: width, height: height)
    }
}
