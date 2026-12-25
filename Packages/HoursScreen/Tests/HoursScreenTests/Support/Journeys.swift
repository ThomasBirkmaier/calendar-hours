import Foundation
import HoursCore

@testable import HoursScreen

/// A screen with the settings open and what can be changed there, on Wednesday, 14 October 2026.
struct Journeys {
    /// Thursday, 5 March 2026, the day that stands for the first week of its month.
    static let spring = Day(5, 3, 2_026)

    var screen = Screen.on()
    let scenario: Scenario
    let facts: Facts

    init() throws {
        var invented = Scenario()
        try invented.setTarget(36)
        invented.addAllDay(
            "May Day",
            on: Day(1, 5, 2_026)...Day(1, 5, 2_026),
            in: Scenario.holidays,
        )
        (scenario, facts) = (invented, invented.facts)
        screen.fit(picture(longest: 45), at: start - 20)
        screen.take(.tap(.settings(nil)), at: start - 9)
    }

    /// Returns the change to another weekly target from a month on.
    static func target(_ hours: Int?, from month: Month) -> SettingsChange {
        .target(TargetChange(target: hours.map { .hours($0) }, month: month))
    }

    /// Returns a picture in which one week has these hours.
    func picture(longest hours: Double) -> StripPicture {
        let column = WeekColumn.of([(hours, .home)], target: 36)
        let weeks = [Weeks.number(of: screen.today): column]
        return StripPicture(weeks, today: screen.today)
    }

    /// Changes a setting, by default the weekly target from March on.
    mutating func change(
        _ change: SettingsChange = target(30, from: Month(3, of: 2_026)),
        at moment: Date = start,
    ) {
        screen.show(change, in: scenario.settings, facts, at: moment)
    }

    /// Returns when the figures turn, or nil when they do not wait.
    func arrival(after moment: Date) -> Date? { screen.arrival(after: moment) }

    /// Returns the days that the figures tell of in every frame of some seconds, each one once.
    func days(from moment: Date, for seconds: Double) -> [Day] {
        stride(from: 0, through: seconds, by: frame)
            .reduce(into: []) { days, step in
                let day = screen.day(at: moment + step)
                if days.last != day { days.append(day) }
            }
    }
}
