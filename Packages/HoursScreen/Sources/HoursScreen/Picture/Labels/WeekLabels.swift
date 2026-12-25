import HoursCore

/// Writes what stands below the weeks: the dates of their Mondays, or their hours in an open month
/// and with one calendar on the strip.
struct WeekLabels {
    let scale: StripScale
    let texts: StripTexts
    /// The number of the present week.
    let present: Int

    private var pose: Pose { scale.pose }
    /// How much is seen of what stands there while a few weeks are read, from 0 to 1.
    private var seenInWeek: Double {
        pose.oneWeek.part(of: Design.Label.datesCome) * pose.calendar.turning
    }
    /// How much is seen of the hours while a month is read, from 0 to 1.
    ///
    /// They are there only as long as those of two weeks have room beside each other.
    private var seenInMonth: Double {
        typealias Label = Design.Label
        return (1 - pose.passing) * (1 - pose.oneWeek).part(of: Label.hoursCome)
            * scale.width.part(of: Label.hoursFit) * (1 - scale.share.part(of: Label.hoursGo))
            * pose.calendar.turning
    }

    /// Returns the labels of some weeks.
    ///
    /// Two kinds of them never stand there at once. Each one has gone before another one comes.
    func marks(of weeks: ClosedRange<Int>) -> [Mark] {
        guard pose.unit == .week else { return hoursInMonth(of: weeks) }
        return weeks.compactMap { week in
            pose.shownCalendar.map { hours(of: $0, in: week) } ?? date(of: week)
        }
    }

    /// Returns the date of a week, or nil when it is not seen.
    ///
    /// The date of the present week has the colour of now as soon as the cursor has left the week.
    /// Where hours take the place of the dates, a tick says the same.
    private func date(of week: Int) -> Mark? {
        let opacity = seenInWeek * opacity(at: week)
        guard opacity > 0 else { return nil }
        let isNow = week == present && week != pose.nearestWeek
        return mark(texts.date(of: week), below: week, isBold: isNow)
            .turned(to: .now, isNow ? 1 : 0)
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
        guard hours.isEmpty else { return mark(hours, below: week).faded(to: opacity) }
        guard week == pose.nearestWeek else { return nil }
        let way = abs(Double(week) - pose.week)
        return mark(texts.date(of: week), below: week).faded(to: opacity * way.turning)
    }

    /// Returns the hours of those of some weeks that lie in the frame of a month, or nothing when
    /// they are not seen.
    private func hoursInMonth(of weeks: ClosedRange<Int>) -> [Mark] {
        let seen = seenInMonth
        guard seen > 0 else { return [] }
        let framed = Framed(pose).month
        return weeks.compactMap { week in
            let (month, part) = month(of: week)
            let opacity = seen * framed.share(of: Double(week)) * opacity(at: week) * part
            guard opacity > 0 else { return nil }
            let hours = texts.hours(of: pose.shownCalendar, in: week, of: month)
            guard !hours.isEmpty else { return nil }
            let room = room(below: week, width: scale.width(at: Pose.quarter))
            let label = Label(texts: hours, Design.Label.read, room: room, .center)
            return Mark(form: .label(label), tone: .ink, opacity: opacity)
        }
    }

    /// Returns the month whose days count in the hours of a week, and how much of these hours is
    /// seen, from 0 to 1.
    ///
    /// A week that lies in two months has other hours in each of them. While the frame goes from
    /// one to the other, those of the first have gone before those of the second come.
    private func month(of week: Int) -> (month: Period, part: Double) {
        let framed = Months.month(pose.nearestMonth)
        guard Weeks.touching(framed).contains(week) else {
            return (Period(.month, containing: Weeks.thursday(of: week)), 1)
        }
        let isShared =
            Weeks.week(week).days.lowerBound.month != Weeks.week(week).days.upperBound.month
        let way = abs(pose.month - Double(pose.nearestMonth))
        return (framed, isShared ? way.turning : 1)
    }

    /// Returns a text below a week while a few weeks are seen.
    ///
    /// It stands out more and more as it goes into the glass, and is bold when its week is the one
    /// at the cursor or when it has to be.
    private func mark(_ texts: [String], below week: Int, isBold: Bool = false) -> Mark {
        let near = 1 - abs(Double(week) - pose.week)
        let style =
            isBold || week == pose.nearestWeek ? Design.Label.read : Design.Label.plain
        let room = room(below: week, width: scale.width(at: Pose.zooms.lowerBound))
        return Mark(
            form: .label(Label(texts: texts, style, room: room, .center)),
            tone: .soft,
            opacity: 1,
        )
        .turned(to: .ink, near.part(of: Design.Label.turns))
    }

    /// Returns the room of a text below a week.
    ///
    /// It is as wide as a week where the strip comes to rest. So the form of a text never changes
    /// on the way, and at rest no two texts can meet, whatever the font.
    private func room(below week: Int, width: Double) -> Box {
        let left = scale.middle(of: week) - width.half
        return scale.room(on: Design.Label.first, Design.Label.plain, from: left, width: width)
    }

    /// Returns how much of the text below a week is seen, because the edge of the screen would cut
    /// it.
    private func opacity(at week: Int) -> Double {
        let middle = scale.middle(of: week)
        return min(middle - scale.frame.left, scale.frame.right - middle)
            .part(of: Design.Label.edgeFades)
    }
}
