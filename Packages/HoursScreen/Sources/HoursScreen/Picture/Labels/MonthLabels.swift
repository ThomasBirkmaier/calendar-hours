import HoursCore

/// Writes the names of the months below the strip, and in a year their figures above the names.
struct MonthLabels {
    let scale: StripScale
    let texts: StripTexts

    /// Returns the months that are seen.
    ///
    /// A year has names of its own, which come only when the others have gone.
    func labels() -> [MonthLabel] {
        typealias Label = Design.Label
        let strip = 1 - scale.year.part(of: Label.namesGo)
        let year = scale.year.part(of: Label.yearComes)
        return strip > 0 ? onStrip(opacity: strip) : year > 0 ? inYear(opacity: year) : []
    }

    /// Returns the names of all months of which a part is seen, each at its first week.
    private func onStrip(opacity: Double) -> [MonthLabel] {
        let weeks = scale.visible
        let first = Weeks.thursday(of: weeks.lowerBound).month
        let last = Weeks.thursday(of: weeks.upperBound).month
        return (first...last)
            .compactMap { month in
                guard let room = room(of: month) else { return nil }
                let names = [month.name, month.shortName]
                return MonthLabel(
                    id: Months.number(of: month),
                    name: mark(of: month, names, room, .leading).faded(to: opacity),
                    figure: nil,
                )
            }
    }

    /// Returns the room behind the line of a month, or nil when nothing is left of it beside an
    /// edge of the screen.
    private func room(of month: Month) -> Box? {
        typealias Label = Design.Label
        let period = Period(.month, containing: month.first)
        let (last, next) = (period.advanced(by: -1), period.advanced(by: 1))
        let start = line(of: period) + frameEnds(after: last)
        let end = line(of: next) - frameBegins(before: next)
        let left = max(start + Label.besideLine, scale.frame.left + Label.left)
        let right = min(end - Label.besideLine, scale.frame.right - Label.right)
        guard right > left else { return nil }
        // Over the days on site, a name rises to where the hours of the weeks have stood, or their
        // dates before the month.
        let rise =
            scale.share.part(of: Label.namesRise) * scale.pose.oneMonth.part(of: Label.hoursCome)
        let foot = Label.second.mixed(with: Label.secondOfDays, rise)
        return scale.room(on: foot, Label.plain, from: left, width: right - left)
    }

    /// Returns how far before the line of a month the frame around it begins.
    ///
    /// The frame has all weeks that touch its month, so it can reach over a line into the month
    /// beside it. The name of that month stands outside, where no side of the frame crosses it.
    private func frameBegins(before month: Period) -> Double {
        let weeks = Weeks.first(in: month) - Weeks.touching(month).lowerBound
        return Double(weeks) * scale.width * framed(month)
    }

    /// Returns how far after the line of the next month the frame around a month ends.
    private func frameEnds(after month: Period) -> Double {
        let next = Weeks.first(in: month.advanced(by: 1))
        return Double(Weeks.touching(month).upperBound + 1 - next) * scale.width * framed(month)
    }

    /// Returns how far the frame has come to a month, from 0 to 1.
    private func framed(_ month: Period) -> Double {
        let number = Double(Months.number(of: month.days.lowerBound.month))
        return max(1 - abs(scale.pose.month - number), 0) * scale.pose.framesMonth
    }

    /// Returns the twelve months below a whole year.
    ///
    /// Each one has a twelfth of the year, because the columns of a month with four weeks are too
    /// narrow for some names. Where a twelfth is too narrow as well, all of them have one letter,
    /// and in the narrowest windows smaller figures. The width of the year at rest decides, so
    /// nothing changes on the way.
    private func inYear(opacity: Double) -> [MonthLabel] {
        typealias Label = Design.Label
        let months = Period(.year, containing: scale.day).parts
        let start = scale.place(of: scale.pose.firstWeek) - scale.width.half
        let end = scale.place(of: scale.pose.lastWeek) + scale.width.half
        let part = (end - start) / Double(months.count)
        let width = part - Label.between
        let widthAtRest =
            part * scale.width(at: Pose.zooms.upperBound) / scale.width - Label.between
        // Beside its days a year is narrower, but three letters that fit without them still do.
        let twelfth = scale.yearOfHours / Double(months.count) - Label.between
        // The figures of the work go before those of days or of a calendar come.
        let turning = scale.share.turning * scale.pose.calendar.turning
        return months.enumerated()
            .map { index, period in
                let month = period.days.lowerBound.month
                let left = start + Double(index) * part + Label.between.half
                let letter = String(month.name.prefix(1))
                let names = twelfth < Label.shortMonth ? [letter] : [month.shortName]
                let name = scale.room(
                    on: Label.secondInYear,
                    Label.plain,
                    from: left,
                    width: width,
                )
                // A small figure needs the whole twelfth, and its digits still leave a space.
                let place = left - Label.between.half
                let isSmall = widthAtRest < Label.figure
                let style = isSmall ? Label.small : Label.plain
                let figure = scale.room(on: Label.first, style, from: place, width: part)
                return MonthLabel(
                    id: Months.number(of: month),
                    name: mark(of: month, names, name, .center).faded(to: opacity),
                    figure: self.figure(of: period)
                        .map { text in
                            mark(of: month, [text], figure, .center, isSmall: isSmall)
                        }
                        .map { $0.faded(to: opacity * turning) },
                )
            }
    }

    /// Returns the hours of a month, or its attendance rate once the days on site are open.
    private func figure(of month: Period) -> String? {
        guard !scale.pose.showsDays else { return texts.rate(of: month) }
        let year = Period(.year, containing: scale.day)
        return texts.hours(of: scale.pose.shownCalendar, in: month, of: year)
    }

    /// Returns where the line of a month stands.
    private func line(of month: Period) -> Double {
        scale.middle(of: Weeks.first(in: month)) - scale.width.half
    }

    /// Returns a text of a month, which stands out when the person reads this month.
    private func mark(
        of month: Month,
        _ texts: [String],
        _ room: Box,
        _ side: Label.Side,
        isSmall: Bool = false,
    ) -> Mark {
        typealias Label = Design.Label
        let isRead = month == scale.day.month
        let (plain, read) = isSmall ? (Label.small, Label.smallRead) : (Label.plain, Label.read)
        let style = isRead ? read : plain
        return Mark(
            form: .label(HoursScreen.Label(texts: texts, style, room: room, side)),
            tone: isRead ? .ink : .soft,
            opacity: 1,
        )
    }
}
