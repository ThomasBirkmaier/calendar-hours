import HoursCore

extension Pose {
    /// How far the rows below an opening week have gone down with the finger, from 0 to 1.
    var falling: Double { opening.part(of: 0...Design.Opening.falling) }

    /// How much is seen of what goes as soon as the settings open in every arrangement, from 0 to
    /// 1: the frames, and the time with the commute of a month or a year.
    var besideSettings: Double {
        1 - settings.part(of: Design.WeekChange.goesForSettings)
    }

    /// How far the hours of a week, a month or a year are open and have their place for themselves,
    /// from 0 to 1.
    ///
    /// The hours of a month or a year stay open behind some of what opens next to them, but a rate,
    /// the days of a week, a list, events and the settings each take the place below them. Each of
    /// these takes as much as it is open itself. So hours that open behind one of them at the same
    /// time have nothing on the way either, and no row moves for them. Those of a week close for
    /// all of it.
    ///
    /// Where the days of the week always stand, its hours are always open. Below those of a month
    /// or a year nothing else has a place there, so only a rate and a calendar on the strip put
    /// them back.
    func openHours(of unit: Period.Unit) -> Double {
        let figure =
            switch unit {
            case .week: standing
            case .month: monthOpen
            case .year: yearOpen
            }
        let wide = page.clamped(to: 0...1)
        let inColumn = [falling, list, events, settings].map { $0.clamped(to: 0...1) * (1 - wide) }
        let shown = calendar.part(of: Design.Open.calendarLeaves) * wide
        let others = unit == .week ? [] : inColumn + [share.clamped(to: 0...1), shown]
        return max(others.reduce(figure.clamped(to: 0...1), -), 0)
    }
}
