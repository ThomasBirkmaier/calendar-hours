import HoursCore

/// Writes what stands below the weeks: the dates of their Mondays, or in an open month their hours.
struct WeekLabels {
    let scale: StripScale
    let texts: StripTexts
    /// The number of the present week.
    let present: Int
    /// Whether these are the labels in the glass, where everything is read.
    let isOnGlass: Bool

    private var pose: Pose { scale.pose }
    /// How much of the hours is seen, from 0 to 1.
    private var hoursSeen: Double {
        typealias Label = Design.Label
        return pose.weekHours * (1 - pose.oneWeek).part(of: Label.hoursCome)
            * (1 - scale.year.part(of: Label.hoursGo)) * (1 - scale.share.part(of: Label.hoursGo))
    }

    /// Returns the labels of some weeks.
    ///
    /// Dates and hours never stand there at once. Both are pale in the middle of the way.
    func marks(of weeks: ClosedRange<Int>) -> [Mark] {
        weeks.compactMap(pose.hasDates ? date : hours)
    }

    /// Returns the date of a week, or nil when it is not seen.
    ///
    /// The date of the present week has the colour of now only where it is clear of the glass, so
    /// that the edge of the glass cuts no date into two colours, and only while dates stand below
    /// the weeks, because a tick says the same in a month.
    private func date(of week: Int) -> Mark? {
        let opacity = pose.oneWeek.part(of: Design.Label.datesCome) * opacity(at: week)
        guard opacity > 0 else { return nil }
        let isPresent = week == present && !isOnGlass
        let isClear = abs(Double(week) - pose.week) > Design.Nearness.clear
        let isRead = isOnGlass || week == pose.nearestWeek || isPresent
        let label = Label(
            texts: texts.date(of: week),
            isRead ? Design.Label.read : Design.Label.plain,
            room: room(below: week),
            .center,
        )
        return Mark(
            form: .label(label),
            tone: isPresent && isClear ? .now : isRead ? .ink : .soft,
            opacity: opacity,
        )
    }

    /// Returns the hours of a week in the frame of a month, or nil when it has none or they are
    /// not seen.
    private func hours(of week: Int) -> Mark? {
        let opacity =
            hoursSeen * Framed(pose).month.share(of: Double(week)) * opacity(at: week)
        guard opacity > 0 else { return nil }
        let hours = texts.hours(of: week, in: month(of: week))
        guard !hours.isEmpty else { return nil }
        let label = Label(texts: hours, Design.Label.read, room: room(below: week), .center)
        return Mark(form: .label(label), tone: .ink, opacity: opacity)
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

    /// Returns the room of the text below a week.
    ///
    /// It is as wide as the week, so no two texts can meet, whatever the font.
    private func room(below week: Int) -> Box {
        let left = scale.middle(of: week) - scale.width.half
        return scale.room(on: Design.Label.first, from: left, width: scale.width)
    }

    /// Returns how much of the text below a week is seen, because the edge of the screen would cut
    /// it.
    private func opacity(at week: Int) -> Double {
        let middle = scale.middle(of: week)
        return min(middle - scale.frame.left, scale.frame.right - middle)
            .part(of: Design.Label.edgeFades)
    }
}
