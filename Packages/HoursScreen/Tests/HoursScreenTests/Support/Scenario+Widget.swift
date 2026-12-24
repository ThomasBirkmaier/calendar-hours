import Foundation
import HoursCore
import Testing

@testable import HoursScreen

extension Scenario {
    /// The calendars as they were at the look of the app.
    private struct Store: CalendarStore {
        let snapshot: Snapshot

        var access: CalendarAccess { snapshot.access }
        var calendars: [DeviceCalendar] { snapshot.calendars }

        func events(in _: DateInterval, clock _: DayClock) -> [CalendarEvent] { snapshot.events }
    }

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
        region: String = "en_GB",
    ) throws -> WidgetPage {
        let time = read ?? self.time
        let schedule = WidgetSchedule(readingAt: time, clock: clock)
        let store = Store(snapshot: reading.snapshot)
        let snapshot = Snapshot(of: [schedule.days], clock: clock, at: time, in: store)
        let entry = try #require(schedule.entries.last { $0.date <= seen ?? time })
        return WidgetPage(
            form,
            at: entry,
            Facts(Reading(snapshot, settings: settings), at: moment),
            Formats(locale: Locale(identifier: region)),
        )
    }
}
