import HoursCore

@testable import HoursScreen

extension Scenario {
    /// The clock on the wall at this moment.
    var wallClock: WallClock { WallClock(Formats.british.wholeHours, at: time, clock) }

    /// Returns the week of a day with its events, by default this week.
    func times(of day: Day? = nil) -> WeekTimes? {
        let week = Period(.week, containing: day ?? today)
        let known = facts
        return WeekTimes(week, above: WeekColumn(week, known), known, .british)
    }
}
