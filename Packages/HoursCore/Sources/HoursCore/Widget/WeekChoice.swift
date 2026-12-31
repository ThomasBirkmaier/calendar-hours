public import Foundation

/// The week that somebody has chosen in a widget in place of the present one.
///
/// It lasts for a few minutes only, because whoever looks at the widget later wants to see the
/// present week.
public struct WeekChoice: Hashable, Sendable {
    /// Five minutes.
    private static let duration: TimeInterval = 300

    /// The week.
    public let week: Period
    /// When it was chosen.
    public let time: Date

    /// From when on the present week stands there again.
    var end: Date { time + Self.duration }

    /// Creates a choice.
    ///
    /// - Parameters:
    ///   - week: The chosen week. The present one or a later one is as good as no choice.
    ///   - time: When it was chosen.
    public init(_ week: Period, at time: Date) {
        self.week = week
        self.time = time
    }

    /// Returns whether the week stands in the place of the present one at a time.
    ///
    /// It does not when somebody has set the clock back since, because it would then stay longer
    /// than it should. A week that was the present one when it was chosen is no choice after
    /// midnight either.
    func counts(at moment: Date, _ clock: DayClock) -> Bool {
        (time..<end).contains(moment) && week.days.upperBound < clock.day(of: time)
    }
}
