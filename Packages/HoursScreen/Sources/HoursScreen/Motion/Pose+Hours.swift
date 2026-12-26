import HoursCore

extension Pose {
    /// How far the rows below an opening week have gone down with the finger, from 0 to 1.
    var falling: Double { opening.part(of: 0...Design.Opening.falling) }

    /// How much is seen of what goes as soon as the settings open, from 0 to 1: the line of the
    /// week with its note, the frames and the time with the commute.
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
    func openHours(of unit: Period.Unit) -> Double {
        let figure =
            switch unit {
            case .week: opening
            case .month: monthOpen
            case .year: yearOpen
            }
        let others = unit == .week ? [] : [share, falling, list, events, settings]
        let rest = others.reduce(figure.clamped(to: 0...1)) { $0 - $1.clamped(to: 0...1) }
        return max(rest, 0)
    }
}
