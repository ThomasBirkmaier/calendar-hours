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
    /// Its reading covers only the days that the widget asks for. A choice is what a tap on a week
    /// of the large widget leaves behind.
    func widget(
        _ form: WidgetPage.Form,
        read: Date? = nil,
        seen: Date? = nil,
        choice: WeekChoice? = nil,
        _ formats: Formats = .british,
    ) throws -> WidgetPage {
        let time = read ?? self.time
        let schedule = WidgetSchedule(
            readingAt: time,
            clock: clock,
            listing: form.listedWeeks,
            choice: choice,
        )
        let snapshot = Snapshot(of: [schedule.days], clock: clock, at: time, in: store)
        let entry = try #require(schedule.entries.last { $0.date <= seen ?? time })
        return WidgetPage(
            form,
            at: entry,
            Facts(Reading(snapshot, settings: settings), by: settings, at: moment),
            formats,
        )
    }

    /// Returns a large widget once somebody has tapped weeks of it one after the other.
    ///
    /// Each week is named by what stands before its days or below its column and has the time of
    /// the tap, in minutes of today. The widget is seen at the last one, unless another time is
    /// given.
    func widget(
        tapping taps: KeyValuePairs<String, Int>,
        in form: WidgetPage.Form = .large,
        seen: Int? = nil,
    ) throws -> WidgetPage {
        var choice: WeekChoice?
        for (label, minutes) in taps {
            let time = time(on: today, minutes)
            let weeks = try widget(form, read: choice?.time ?? time, seen: time, choice: choice)
                .weeks
            let week = try #require(weeks.first { !$0.isRead && $0.label == label })
            choice = WeekChoice(Weeks.week(week.id), at: time)
        }
        let last = try #require(choice)
        let time = seen.map { self.time(on: today, $0) }
        return try widget(form, read: last.time, seen: time, choice: last)
    }

    /// Adds work without a break from the start of a day on, in hours and minutes.
    mutating func addWork(from day: Day, _ hours: Int, _ minutes: Int = 0) {
        add("Project", on: day, 0..<at(hours, minutes))
    }

    /// Adds work to the days of a week from Monday on, in minutes, with a commute on some of them.
    mutating func addWeek(from monday: Day, _ hours: [Int], onSite: [Weekday] = []) {
        for (day, minutes) in zip(monday...monday.advanced(by: 6), hours) {
            addWork(lasting: minutes, on: [day])
            if onSite.contains(day.weekday) { addCommute(on: day) }
        }
    }
}

extension WidgetPage {
    /// The weeks below the glass, from the top to the bottom.
    var list: [Week] { Array(weeks.dropFirst()) }
}
