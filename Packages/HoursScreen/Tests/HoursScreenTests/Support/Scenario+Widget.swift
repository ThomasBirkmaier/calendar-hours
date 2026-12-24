import Foundation
import HoursCore
import Testing

@testable import HoursScreen

extension Scenario {
    /// Returns a time of day; the minutes count from the start of the day.
    func time(on day: Day, _ minutes: Int) -> Date {
        clock.start(of: day) + Double(minutes * 60)
    }

    /// Returns what a widget shows that has read the calendars at one time, by default noon of
    /// today, and is seen at another one, by default at once.
    ///
    /// Its reading covers only the days that the widget asks for.
    func widget(
        _ form: WidgetPage.Form,
        read: Date? = nil,
        seen: Date? = nil,
        _ formats: Formats = .british,
    ) throws -> WidgetPage {
        let time = read ?? self.time
        let schedule = WidgetSchedule(readingAt: time, clock: clock)
        let snapshot = Snapshot(of: [schedule.days], clock: clock, at: time, in: store)
        let entry = try #require(schedule.entries.last { $0.date <= seen ?? time })
        return WidgetPage(
            form,
            at: entry,
            Facts(Reading(snapshot, settings: settings), by: settings, at: moment),
            formats,
        )
    }
}
