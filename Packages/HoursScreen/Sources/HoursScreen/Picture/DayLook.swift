import HoursCore

/// What is seen of a day in a column of hours and in the grid of days, in parts from 0 to 1.
///
/// At rest each part is all or nothing. It lies between both while the day goes from what was known
/// of it to what is known now.
struct DayLook: Hashable {
    /// How much of a block there is, which a day has for its hours, or in the grid of days for its
    /// place alone.
    var block: Double
    /// How much of the block stands in the column, because a day without hours has no height there.
    var stands: Double
    /// How much of the block is filled, as on site, and not only outlined, as at home.
    ///
    /// For somebody who does not use days on site nothing tells days apart, so all are filled.
    var filled: Double
    /// How much of the block stays in the grid of days.
    ///
    /// A day off has none there, whatever was done on it, because it counts as a day off. For
    /// somebody who does not use days on site it counts as nothing, so each weekday with hours has
    /// a block, and none vanishes from a grid that is still open when they end.
    var stays: Double
    /// How much of a dot there is, which marks every other weekday in the grid.
    var dot: Double
    /// How much of the dot is that of a day off, which is larger.
    var off: Double
    /// How far the dot has its date beside it, because there was work on this day off.
    var dated: Double

    /// How much of a block there is in the column.
    var inColumn: Double { block * stands }
    /// How much of a full block there is in the column.
    var filledInColumn: Double { inColumn * filled }

    /// Returns the look a part of the way to another one.
    ///
    /// A block or a dot that comes or goes does so in one form.
    func mixed(with next: Self, _ part: Double) -> Self {
        let form = { (form: KeyPath<Self, Double>, thing: KeyPath<Self, Double>) in
            let before = self[keyPath: thing] > 0 ? self : next
            let after = next[keyPath: thing] > 0 ? next : self
            return before[keyPath: form].mixed(with: after[keyPath: form], part)
        }
        return Self(
            block: block.mixed(with: next.block, part),
            stands: form(\.stands, \.block),
            filled: form(\.filled, \.block),
            stays: form(\.stays, \.block),
            dot: dot.mixed(with: next.dot, part),
            off: form(\.off, \.dot),
            dated: form(\.dated, \.dot),
        )
    }
}

extension DayLook {
    /// Creates the look of a day at rest.
    ///
    /// - Parameters:
    ///   - weekday: The weekday, because nothing is expected of a weekend.
    ///   - hasHours: Whether anything was done on the day.
    ///   - kind: What the day is for the attendance rate, or nil at a weekend, for somebody who
    ///     does not use days on site and as long as it is not certain.
    ///   - countsDaysOnSite: Whether days on site look different from days at home.
    ///   - isOff: Whether the day is off.
    ///   - isCertain: Whether no calendar is missing that could make it a day off.
    init(
        _ weekday: Weekday,
        hasHours: Bool,
        kind: DayKind?,
        countsDaysOnSite: Bool,
        isOff: Bool,
        isCertain: Bool,
    ) {
        let isOnSite = kind == .recorded(.onSite)
        let stays =
            kind == nil
            ? weekday.isWorkingDay && hasHours : isOnSite || kind == .recorded(.atHome)
        let hasDot = isCertain && weekday.isWorkingDay && !stays
        self.init(
            block: hasHours || stays ? 1 : 0,
            stands: hasHours ? 1 : 0,
            filled: isOnSite || !countsDaysOnSite ? 1 : 0,
            stays: stays ? 1 : 0,
            dot: hasDot ? 1 : 0,
            off: isOff ? 1 : 0,
            dated: isOff && hasHours ? 1 : 0,
        )
    }
}
