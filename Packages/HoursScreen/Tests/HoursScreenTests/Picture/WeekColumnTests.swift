import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct WeekColumnTests {
    private static let calendars = [CalendarRole.work: "Work", .vacation: "Off"]

    private let today = Day(14, 10, 2_026)
    private let clock = DayClock(timeZone: .current)

    private var week: Period { Period(.week, containing: today) }

    /// Evaluates the week of today: Monday on site, Tuesday off, Saturday and today with work.
    private func evaluation(target: Duration? = .hours(35)) throws -> Evaluation {
        var settings = SettingsDocument()
        for (role, title) in Self.calendars {
            settings.assign(role, to: .init(title: title, account: "Cloud"), at: .now)
        }
        settings.select(EventTitle("Train"), in: .commute, isSelected: true, at: .now)
        if let target { try settings.setTarget(target, from: Month(1, of: 2_026), at: .now) }
        let devices = Self.calendars.values.map { title in
            DeviceCalendar(id: .init(title), description: .init(title: title, account: "Cloud"))
        }
        let tuesday = week.days.lowerBound.advanced(by: 1)
        let events = [
            event("Train", in: "Work", 0, 7..<8), event("Project", in: "Work", 0, 8..<16),
            event("Project", in: "Work", 2, 9..<13), event("Project", in: "Work", 5, 9..<11),
            CalendarEvent(
                calendar: .init("Off"),
                title: .init("Vacation"),
                time: .allDay(tuesday...tuesday),
            ),
        ]
        let rules = EvaluationRules(
            settings,
            calendars: CalendarAssignment(settings, calendars: devices),
        )
        return Evaluation(of: week.days, events: events, rules: rules, clock: clock)
    }

    private func event(
        _ title: String,
        in calendar: String,
        _ day: Int,
        _ hours: Range<Int>,
    ) -> CalendarEvent {
        let start = clock.start(of: week.days.lowerBound.advanced(by: day))
        return CalendarEvent(
            calendar: .init(calendar),
            title: .init(title),
            time: .init(
                from: start + Double(hours.lowerBound) * 3_600,
                to: start + Double(hours.upperBound) * 3_600,
            ),
        )
    }

    @Test
    func `a week shows its days as the evaluation has them`() throws {
        let column = try #require(WeekColumn(week, in: evaluation(), today: today))
        #expect(column.days.map(\.hours) == [8, 0, 4, 0, 0, 2, 0])
        #expect(column.days.map(\.kind) == [.onSite, .off, .home, .open, .open, nil, nil])
        #expect(column.target == 28)
        #expect(column.stack.map(\.weekday) == [.monday, .saturday, .wednesday])
        #expect(column.hours == 14)
    }

    @Test
    func `a week without a weekly target has no target`() throws {
        let column = try #require(WeekColumn(week, in: evaluation(target: nil), today: today))
        #expect(column.target == nil && column.hours == 14)
    }

    @Test
    func `a day that has passed without a record is not one that lies ahead`() throws {
        let friday = today.advanced(by: 2)
        let column = try #require(WeekColumn(week, in: evaluation(), today: friday))
        #expect(column.days[3].kind == .notRecorded)
        #expect(column.days[4].kind == .open)
    }

    @Test
    func `a week that has not been read has no column`() throws {
        let next = week.advanced(by: 1)
        #expect(try WeekColumn(next, in: evaluation(), today: today) == nil)
    }
}
