import Foundation
import HoursCore

@testable import HoursScreen

extension Scenario {
    /// Returns what the home screen says about a month or a year, by default about that of today
    /// and with nothing open.
    func row(
        _ unit: Period.Unit,
        of day: Day? = nil,
        _ formats: Formats = .british,
        beside open: Place.Open? = nil,
    ) -> PeriodRow {
        PeriodRow(of: Period(unit, containing: day ?? today), state(open), facts, formats)
    }

    /// Adds a work event that lasts a number of minutes on each of some days.
    mutating func addWork(lasting minutes: Int, on days: some Sequence<Day>) {
        for day in days { add("Project", on: day, at(1)..<(at(1) + minutes)) }
    }

    /// Records the weekdays of a month one after the other, those on site first.
    ///
    /// Behind them, some weekdays have no event. Today is then the first weekday behind these, or
    /// the last day of the month when there is none.
    mutating func record(_ month: Month, onSite: Int, atHome: Int, empty: Int = 0) {
        let days = month.days.filter(\.weekday.isWorkingDay)
        for day in days.prefix(onSite) { addCommute(on: day) }
        addWork(lasting: at(8), on: days.prefix(onSite + atHome))
        today = days.dropFirst(onSite + atHome + empty).first ?? month.days.upperBound
    }

    /// Sets the goal on site, or removes it.
    mutating func setGoal(_ percent: Int?) {
        if let goal = percent.flatMap(OnSiteGoal.init) {
            settings.setOnSiteGoal(goal, at: start)
        } else {
            settings.removeOnSiteGoal(at: start)
        }
    }
}
