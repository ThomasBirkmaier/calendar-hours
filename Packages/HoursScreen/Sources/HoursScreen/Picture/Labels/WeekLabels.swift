import HoursCore

/// Writes what stands below the weeks: the dates of their Mondays, or their hours in an open month
/// and with one calendar on the strip.
struct WeekLabels {
    let scale: StripScale
    let texts: StripTexts
    /// The number of the present week.
    let present: Int
    /// Whether these are the labels in the glass, where everything is read.
    let isOnGlass: Bool

    private var pose: Pose { scale.pose }
    /// How much is seen of what stands there while a few weeks are read, from 0 to 1.
    private var seenInWeek: Double {
        pose.oneWeek.part(of: Design.Label.datesCome) * pose.calendar.turning
    }
    /// How much is seen of the hours while a month is read, from 0 to 1.
    private var seenInMonth: Double {
        typealias Label = Design.Label
        return (1 - pose.passing) * (1 - pose.oneWeek).part(of: Label.hoursCome)
            * (1 - scale.year.part(of: Label.hoursGo)) * (1 - scale.share.part(of: Label.hoursGo))
            * pose.calendar.turning
    }

    /// Returns the labels of some weeks.
    ///
    /// Two kinds of them never stand there at once. Each one has gone before another one comes.
    func marks(of weeks: ClosedRange<Int>) -> [Mark] {
        weeks.compactMap { week in
            guard pose.unit == .week else { return hoursInMonth(of: week) }
            return pose.shownCalendar.map { hours(of: $0, in: week) } ?? date(of: week)
        }
    }

    /// Returns the date of a week, or nil when it is not seen.
    ///
    /// The date of the present week has the colour of now only where it is clear of the glass, so
    /// that the edge of the glass cuts no date into two colours. Where hours take the place of the
    /// dates, a tick says the same.
    private func date(of week: Int) -> Mark? {
        let opacity = seenInWeek * opacity(at: week)
        guard opacity > 0 else { return nil }
        let isPresent = week == present && !isOnGlass
        let isClear = abs(Double(week) - pose.week) > Design.Nearness.clear
        let isRead = isOnGlass || week == pose.nearestWeek || isPresent
        return mark(texts.date(of: week), below: week, isRead: isRead)
            .turned(to: .now, isPresent && isClear ? 1 : 0)
            .faded(to: opacity)
    }

    /// Returns the hours of a calendar in a week, or nil when it has none or they are not seen.
    ///
    /// Only the week that is read has its date where it has no hours, so it always says which it
    /// is. This date goes on the way to the next week.
    private func hours(of calendar: CalendarID, in week: Int) -> Mark? {
        let opacity = seenInWeek * opacity(at: week)
        guard opacity > 0 else { return nil }
        let hours = texts.hours(of: calendar, in: week, of: Weeks.week(week))
        let isNearest = week == pose.nearestWeek
        guard hours.isEmpty else {
            return mark(hours, below: week, isRead: isOnGlass || isNearest).faded(to: opacity)
        }
        guard isNearest else { return nil }
        let way = abs(Double(week) - pose.week)
        return mark(texts.date(of: week), below: week, isRead: true)
            .faded(to: opacity * way.turning)
    }

    /// Returns the hours of a week in the frame of a month, or nil when it has none or they are
    /// not seen.
    private func hoursInMonth(of week: Int) -> Mark? {
        let opacity =
            seenInMonth * Framed(pose).month.share(of: Double(week)) * opacity(at: week)
        guard opacity > 0 else { return nil }
        let hours = texts.hours(of: pose.shownCalendar, in: week, of: month(of: week))
        return hours.isEmpty ? nil : mark(hours, below: week, isRead: true).faded(to: opacity)
    }

    /// Returns the month whose days count in the hours of a week.
    ///
    /// It is the one that is read. While the frame goes to another one, the weeks that it leaves
    /// still have the hours of their own month.
    private func month(of week: Int) -> Period {
        let read = Period(.month, containing: scale.day)
        return Weeks.touching(read).contains(week)
            ? read : Period(.month, containing: Weeks.thursday(of: week))
    }

    /// Returns a text below a week, which stands out when it is read.
    ///
    /// Its room is as wide as the week, so no two texts can meet, whatever the font.
    private func mark(_ texts: [String], below week: Int, isRead: Bool) -> Mark {
        let left = scale.middle(of: week) - scale.width.half
        let room = scale.room(on: Design.Label.first, from: left, width: scale.width)
        let style = isRead ? Design.Label.read : Design.Label.plain
        return Mark(
            form: .label(Label(texts: texts, style, room: room, .center)),
            tone: isRead ? .ink : .soft,
            opacity: 1,
        )
    }

    /// Returns how much of the text below a week is seen, because the edge of the screen would cut
    /// it.
    private func opacity(at week: Int) -> Double {
        let middle = scale.middle(of: week)
        return min(middle - scale.frame.left, scale.frame.right - middle)
            .part(of: Design.Label.edgeFades)
    }
}
