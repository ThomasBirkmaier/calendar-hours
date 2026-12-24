import HoursCore

/// Writes the dates of the Mondays below the weeks.
struct WeekLabels {
    let scale: StripScale
    let texts: StripTexts
    /// The number of the present week.
    let present: Int
    /// Whether these are the labels in the glass, where everything is read.
    let isOnGlass: Bool

    /// Returns the labels of some weeks.
    func marks(of weeks: ClosedRange<Int>) -> [Mark] { weeks.compactMap(date) }

    /// Returns the date of a week, or nil when it is not seen.
    ///
    /// The date of the present week has the colour of now only where it is clear of the glass, so
    /// that the edge of the glass cuts no date into two colours, and only while dates stand below
    /// the weeks, because a tick says the same in a month.
    private func date(of week: Int) -> Mark? {
        let opacity =
            scale.pose.oneWeek.part(of: Design.Label.datesCome) * opacity(at: week)
        guard opacity > 0 else { return nil }
        let isPresent = week == present && !isOnGlass
        let isClear = abs(Double(week) - scale.pose.week) > Design.Nearness.clear
        let isRead = isOnGlass || week == scale.pose.nearestWeek || isPresent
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
