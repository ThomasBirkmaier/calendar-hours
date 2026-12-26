import HoursCore

/// The line below the hours of a month or a year, in parts of its length.
public struct HoursLine: Hashable, Sendable {
    /// How far the actual hours fill the line.
    public let filled: Double
    /// Where the target hours end, or nil when there are none to work.
    public let target: Double?
}

extension HoursLine {
    /// Creates the line of a period, or nil when a cause withholds the target hours, without which
    /// a length says nothing.
    init?(of period: Period, _ facts: Facts) {
        guard facts.knows(.targetHours) else { return nil }
        let summary = facts.summary(of: period).content
        filled = Self.place(of: summary?.actual ?? .zero, target: summary?.target)
        target = summary?.target.flatMap { $0 > .zero ? Design.HoursLine.target : nil }
    }

    /// Returns where some of the hours of a period end on its line.
    ///
    /// Without target hours the line has no scale. It is then empty or full up to the usual end,
    /// so all lines on the screen end at the same place.
    static func place(of hours: Duration, target: Duration?) -> Double {
        guard let target, target > .zero else {
            return hours > .zero ? Design.HoursLine.target : 0
        }
        return min(hours / target * Design.HoursLine.target, 1)
    }
}
