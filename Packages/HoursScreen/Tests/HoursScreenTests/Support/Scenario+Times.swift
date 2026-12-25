import HoursCore

@testable import HoursScreen

extension Scenario {
    /// Returns the week of a day with its events, by default this week.
    func times(of day: Day? = nil) -> WeekTimes? {
        let week = Period(.week, containing: day ?? today)
        let known = facts
        return WeekTimes(week, above: WeekColumn(week, known), known, .british)
    }
}
