import Foundation
import HoursCore

extension Scenario {
    /// Returns the titles of a calendar, or those of the work without one, from top to bottom.
    ///
    /// Each has its hours and, behind a colon, the days in their month on which its events stand,
    /// such as “Run 2: 12, 14”.
    func titles(
        of calendar: CalendarID? = training,
        in unit: Period.Unit = .week,
        with day: Day = .monday,
    ) -> [String] {
        let period = Period(unit, containing: day)
        return evaluation(of: period.days).titles(of: calendar, in: period)
            .map { title in
                let days = title.events.map { event in
                    max(clock.day(of: event.time.start), period.days.lowerBound).numberInMonth
                }
                let hours = HoursFormat.english.hoursOfDay(title.hours)
                let stand = days.map(String.init).joined(separator: ", ")
                return "\(title.title.text) \(hours): \(stand)"
            }
    }
}
