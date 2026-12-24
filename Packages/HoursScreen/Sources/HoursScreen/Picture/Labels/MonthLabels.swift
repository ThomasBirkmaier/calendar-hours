import HoursCore

/// Writes the names of the months below the strip.
struct MonthLabels {
    let scale: StripScale

    /// Returns the names that are seen.
    ///
    /// A year has names of its own, which come only when the others have gone.
    func marks() -> [Mark] {
        typealias Label = Design.Label
        let strip = 1 - scale.year.part(of: Label.namesGo)
        return strip > 0
            ? onStrip().map { $0.faded(to: strip) }
            : ofYear().map { $0.faded(to: scale.year.part(of: Label.yearComes)) }
    }

    /// Returns the names of all months of which a part is seen, each at its first week.
    private func onStrip() -> [Mark] {
        let weeks = scale.visible
        let first = Weeks.thursday(of: weeks.lowerBound).month
        let last = Weeks.thursday(of: weeks.upperBound).month
        return (first...last).compactMap(name)
    }

    /// Returns the name of a month behind its line, or nil when it has no room beside an edge of
    /// the screen.
    private func name(of month: Month) -> Mark? {
        typealias Label = Design.Label
        let period = Period(.month, containing: month.first)
        let left = max(line(of: period) + Label.besideLine, scale.frame.left + Label.left)
        let next = line(of: period.advanced(by: 1))
        let right = min(next - Label.besideLine, scale.frame.right - Label.right)
        guard right > left else { return nil }
        let room = scale.room(on: Label.second, from: left, width: right - left)
        return mark(of: month, [month.name, month.shortName], room, .leading)
    }

    /// Returns the names of the twelve months below a whole year.
    ///
    /// Each one has a twelfth of the year, because the columns of a month with four weeks are too
    /// narrow for some names. Where a twelfth is too narrow as well, all of them have one letter.
    private func ofYear() -> [Mark] {
        typealias Label = Design.Label
        let year = scale.day.month.year
        let start = scale.place(of: scale.pose.firstWeek) - scale.width.half
        let end = scale.place(of: scale.pose.lastWeek) + scale.width.half
        let part = (end - start) / Double(Wording.Dates.months.count)
        let isShort = part - Label.between < Label.shortMonth
        return Wording.Dates.months.indices.map { index in
            let month = Month(index + 1, of: year)
            let room = scale.room(
                on: Label.secondInYear,
                from: start + Double(index) * part + Label.between.half,
                width: part - Label.between,
            )
            let letter = String(month.name.prefix(1))
            return mark(of: month, isShort ? [letter] : [month.shortName, letter], room, .center)
        }
    }

    /// Returns where the line of a month stands.
    private func line(of month: Period) -> Double {
        scale.middle(of: Weeks.first(in: month)) - scale.width.half
    }

    /// Returns the name of a month, which stands out when the person reads this month.
    private func mark(of month: Month, _ texts: [String], _ room: Box, _ side: Label.Side) -> Mark {
        let isRead = month == scale.day.month
        let style = isRead ? Design.Label.read : Design.Label.plain
        return Mark(
            form: .label(Label(texts: texts, style, room: room, side)),
            tone: isRead ? .ink : .soft,
            opacity: 1,
        )
    }
}
