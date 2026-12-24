import HoursCore

extension StripScale {
    /// The names of all months of which a part is seen.
    private var monthsOnStrip: [Mark] {
        let first = Weeks.thursday(of: visible.lowerBound).month
        let last = Weeks.thursday(of: visible.upperBound).month
        return (first...last).compactMap(name)
    }

    /// The names of the twelve months below a whole year.
    ///
    /// Each one has a twelfth of the year, because the columns of a month with four weeks are too
    /// narrow for some names. Where a twelfth is too narrow as well, all of them have one letter.
    private var monthsOfYear: [Mark] {
        let start = cursor + (pose.firstWeek - pose.week) * width - width.half
        let part = (pose.lastWeek - pose.firstWeek + 1) * width / Double(Wording.Dates.months.count)
        let rooms = part - Design.Label.side
        return Wording.Dates.months.enumerated()
            .map { index, name in
                let texts = [Wording.Dates.short(name), String(name.prefix(1))]
                let label = Label(
                    texts: rooms < Design.Label.shortMonth ? texts.suffix(1) : texts,
                    Design.Label.plain,
                    room: Box(
                        left: start + Double(index) * part + Design.Label.side.half,
                        top: base + Design.Label.height,
                        width: rooms,
                        height: Design.Label.height,
                    ),
                    .center,
                )
                return Mark(form: .label(label), tone: .ink, opacity: 1)
            }
    }

    /// Returns the dates of the Mondays below the columns and the names of the months below them.
    ///
    /// The room of a date is its column and the room of a month its columns, as far as they are
    /// seen. So no two labels can meet, whatever the font. A year has names of its own, which come
    /// only when the others have gone.
    func labels(_ dates: DateFormat, today: Day) -> [Mark] {
        let fading = 1 - (year + year)
        return visible.map { date(of: $0, dates, today: today) }
            + (fading > 0 ? monthsOnStrip : monthsOfYear).map { $0.faded(to: abs(fading)) }
    }

    /// Returns the label of a week.
    ///
    /// A Monday that lies in the month before that of its week says so, if there is room.
    private func date(of number: Int, _ dates: DateFormat, today: Day) -> Mark {
        let week = Weeks.week(number).days
        let monday = week.lowerBound
        let day = dates.number(monday.numberInMonth)
        let isInMonth = monday.month == Weeks.thursday(of: number).month
        let room = Box(
            left: middle(of: number) - width.half + Design.Label.side,
            top: base,
            width: width - Design.Label.side - Design.Label.side,
            height: Design.Label.height,
        )
        return Mark(
            form: .label(
                Label(
                    texts: isInMonth ? [day] : [dates.date(monday), day],
                    Design.Label.plain,
                    room: room,
                    .center,
                )
            ),
            tone: week.contains(today) ? .today : .soft,
            opacity: 1 - year,
        )
    }

    /// Returns the label of a month, or nil when nothing of it can be seen beside its edge.
    private func name(of month: Month) -> Mark? {
        let period = Period(.month, containing: month.first)
        let (first, next) = (Weeks.first(in: period), Weeks.first(in: period.advanced(by: 1)))
        let start = max(
            middle(of: first) - width.half + Design.Label.side,
            frame.left + Design.Label.edge,
        )
        let end = min(
            middle(of: next) - width.half - Design.Label.side,
            frame.right - Design.Label.edge,
        )
        guard end > start else { return nil }
        let room = Box(
            left: start,
            top: base + Design.Label.height,
            width: end - start,
            height: Design.Label.height,
        )
        let texts = [month.name, month.shortName]
        return Mark(
            form: .label(Label(texts: texts, Design.Label.plain, room: room, .leading)),
            tone: .ink,
            opacity: 1,
        )
    }
}
