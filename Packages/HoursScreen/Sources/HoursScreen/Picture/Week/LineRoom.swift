import HoursCore

/// For how much the line of a week has room when nothing stands beside it, because the person does
/// not use days on site.
///
/// It goes with the column of the week, so nothing jumps when a reading brings another weekly
/// target.
struct LineRoom: Hashable {
    /// The room of a week without a weekly target and without a day off.
    static let usual = Self(hours: 0, part: 0, dots: 0)

    /// The hours that fill it by the weekly target.
    ///
    /// The target of a week without a day off then stands above those of the month and of the year.
    let hours: Double
    /// How far these hours count, from 0 without a weekly target to 1.
    ///
    /// The rest has the scale of the strip.
    let part: Double
    /// How many dots of days off stand behind the hours, for which also a long week has to leave
    /// some room.
    let dots: Double

    /// Returns the room a part of the way to another one.
    ///
    /// Hours that begin or cease to count stay the same meanwhile.
    func mixed(with next: Self, _ way: Double) -> Self {
        let (last, now) = (part > 0 ? hours : next.hours, next.part > 0 ? next.hours : hours)
        return Self(
            hours: last.mixed(with: now, way),
            part: part.mixed(with: next.part, way),
            dots: dots.mixed(with: next.dots, way),
        )
    }

    /// Returns how wide an hour is.
    ///
    /// - Parameters:
    ///   - line: The width of the line.
    ///   - sum: The hours of the week, which never reach beyond the line.
    ///   - strip: The hours for which the strip has room.
    /// - Returns: The width, with which all days and the dots behind them have room.
    func hour(on line: Double, for sum: Double, beside strip: Double) -> Double {
        // However many dots there are, the days keep half of it.
        let free = max(line - dots * Design.DayLine.dotRoom, line.half)
        return min(line / strip.mixed(with: hours, part), free / max(sum, .ulpOfOne))
    }
}

extension LineRoom {
    /// Creates the room of a week from what the calendars say about its days.
    init(of week: Period, _ records: [DayRecord], _ facts: Facts) {
        let whole = facts.wholeLine(of: week)
        let daysOff = facts.knows(.targetHours) ? records.count { $0.dayOff != nil } : 0
        self.init(
            hours: (whole ?? .zero) / .hours(1),
            part: whole == nil ? 0 : 1,
            dots: Double(daysOff),
        )
    }
}
