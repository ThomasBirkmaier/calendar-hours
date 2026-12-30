import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct WidgetPageTests {
    private var scenario = Scenario()

    init() throws {
        try scenario.setTarget(36)
        scenario.addOrdinaryDays(Period(.week, containing: scenario.today).days)
    }

    @Test
    func `only the medium widget shows month, year and attendance rates`() throws {
        for form in [WidgetPage.Form.small, .lockScreen] {
            let rows = try scenario.widget(form).rows
            #expect(rows.map(\.name.title) == ["This week"] && rows.allSatisfy { $0.onSite == nil })
        }
        #expect(try scenario.widget(.medium).rows.compactMap(\.onSite?.rate).count == 3)
    }

    @Test
    mutating func `month and year have their lines and marks as in the app`() throws {
        scenario.setGoal(60)
        let rows = try scenario.widget(.medium).rows
        #expect(rows.map(\.id) == [.week, .month, .year])
        #expect(rows[0].week != nil && rows[0].line == nil && rows[0].upToToday == nil)
        for row in rows.dropFirst() {
            let inApp = scenario.row(row.id)
            #expect(row.line == inApp.line && row.upToToday == inApp.upToToday?.place)
            #expect(row.week == nil && row.line?.target != nil && row.upToToday != nil)
        }
        #expect(rows.map(\.onSite?.goal) == [nil, 0.6, nil])
    }

    @Test
    mutating func `one short text says the most important`() throws {
        let whole = try scenario.widget(.lockScreen)
        #expect(whole.text == "This week 37.5 / 36" && whole.longText == nil)
        scenario.removeCalendar(Scenario.vacation)
        scenario.removeCalendar(Scenario.work)
        let cause = try scenario.widget(.lockScreen)
        #expect(cause.text == "Calendars missing" && cause.longText == "Calendars missing")
        let later = try scenario.widget(
            .lockScreen,
            seen: scenario.time(on: Day(1, 12, 2_026), 0),
        )
        #expect(later.text == "Open app" && later.longText == "Open the app to refresh")
    }

    @Test
    func `the medium widget speaks each period and at last its age`() throws {
        let seen = scenario.time(on: scenario.today, at(17))
        #expect(
            try scenario.widget(.medium, seen: seen).spoken == """
                This week, 12 to 18 October: actual 37.5 hours, target 36 hours. \
                This week, 12 to 18 October: 60 percent on site. \
                October: actual 37.5 hours, target 158.4 hours, target up to today 72 hours. \
                October: 60 percent on site. \
                2026: actual 37.5 hours, target 1,879.2 hours, target up to today 1,476 hours. \
                2026: 60 percent on site. \
                As of 12:00
                """
        )
    }

    @Test
    mutating func `a missing calendar is spoken once, behind the figures that stay`() throws {
        scenario.removeCalendar(Scenario.vacation)
        #expect(
            try scenario.widget(.medium).spoken == """
                This week, 12 to 18 October: actual 37.5 hours. October: actual 37.5 hours. \
                2026: actual 37.5 hours. Vacation calendar missing: Vacation
                """
        )
    }

    @Test
    func `the Lock Screen has no room for the age`() throws {
        let seen = scenario.time(on: scenario.today, at(23))
        #expect(try scenario.widget(.lockScreen, seen: seen).age == nil)
    }

    @Test(arguments: [
        (Day(14, 10, 2_026), "As of 12:00", "As of 12:00"),
        (Day(15, 10, 2_026), "As of Wed 12:00", "As of Wednesday 12:00"),
        (Day(18, 10, 2_026), "As of Wed 12:00", "As of Wednesday 12:00"),
        (Day(19, 10, 2_026), "As of 14 Oct 12:00", "As of 14 October 12:00"),
        (Day(30, 11, 2_026), "As of 14 Oct 12:00", "As of 14 October 12:00"),
    ])
    func `[SR-cb242e3203aa/AK-qqqn] [SR-cb242e3203aa/AK-sfpp] an older age has its day`(
        day: Day,
        text: String,
        spoken: String,
    ) throws {
        let widget = try scenario.widget(.small, seen: scenario.time(on: day, at(23)))
        #expect(widget.age == SpokenText(text: text, spoken: spoken))
        #expect(widget.spoken.hasSuffix(". \(spoken)"))
    }

    @Test(arguments: WidgetPage.Form.allCases)
    func `[SR-d8ac060163a0/AK-qbf7] after the next month a widget asks to open the app`(
        form: WidgetPage.Form
    ) throws {
        let seen = scenario.time(on: Day(1, 12, 2_026), 0)
        let widget = try scenario.widget(form, seen: seen)
        #expect(widget.rows.isEmpty && widget.glass == nil && widget.weeks.isEmpty)
        #expect(widget.age == nil)
        #expect(widget.note?.text == "Open the app to refresh")
        #expect(widget.spoken == "Open the app to refresh")
    }

    @Test
    func `[SR-368881d98c89/AK-x52v] before the first reading the widget has only the names`() throws
    {
        let schedule = WidgetSchedule(readingAt: scenario.time, clock: scenario.clock)
        let entry = try #require(schedule.entries.first)
        let widget = WidgetPage(.medium, at: entry, scenario.unread, .british)
        #expect(widget.rows.map(\.name.title) == ["This week", "October", "2026"])
        #expect(widget.rows.allSatisfy { $0.hours.actual == .waiting && $0.week == nil })
        #expect(widget.text == "This week")
        #expect(widget.note == nil && widget.age == nil)
        #expect(widget.spoken == "This week, 12 to 18 October. October. 2026")
    }
}
