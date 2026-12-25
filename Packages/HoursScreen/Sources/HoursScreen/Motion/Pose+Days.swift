public import HoursCore

extension Pose {
    /// The length of the period whose days on site are seen, or nil while the hours are.
    ///
    /// On the way from one to another it is the one that has more of the way behind it. Days that
    /// close stay those of their period until nothing of them is seen.
    public var daysOnSite: Period.Unit? {
        guard share > 0 else { return nil }
        guard max(monthShare, yearShare) > weekShare else { return .week }
        return monthShare > yearShare ? .month : .year
    }

    /// How much of `share` belongs to the days on site of the week.
    var weekShare: Double {
        max(
            share.clamped(to: 0...1) - monthShare.clamped(to: 0...1) - yearShare.clamped(to: 0...1),
            0,
        )
    }
}
