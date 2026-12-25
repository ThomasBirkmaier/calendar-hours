import HoursCore

@testable import HoursScreen

extension Scenario {
    /// Returns the week of a day with its events, by default this week.
    func times(of day: Day? = nil) -> WeekTimes? {
        WeekTimes(Period(.week, containing: day ?? today), facts, .british)
    }
}
