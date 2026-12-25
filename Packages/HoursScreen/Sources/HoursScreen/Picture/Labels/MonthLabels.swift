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
        if strip > 0 { return onStrip(opacity: strip) }
        return year > 0 ? YearLabels(scale, texts).labels(opacity: year) : []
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
                    name: scale.mark(of: month, names, room, .leading, isSmall: false)
                        .faded(to: opacity),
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
        let start = scale.line(of: period) + frameEnds(after: last)
        let end = scale.line(of: next) - frameBegins(before: next)
        let left = max(start + Label.besideLine, scale.frame.left + Label.left)
        let right = min(end - Label.besideLine, scale.frame.right - Label.right)
        guard right > left else { return nil }
        // Over the days on site, a name rises to where the hours of the weeks have stood, or their
        // dates before the month. In a wide window these dates stand there again.
        let rise =
            scale.share.part(of: Label.namesRise) * scale.pose.oneMonth.part(of: Label.hoursCome)
            * (1 - scale.space.wide.part(of: Design.WideLabel.namesFall))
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
}
