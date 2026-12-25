import HoursCore
import Testing

@testable import HoursScreen

/// The one figure of a small or a round widget.
struct WidgetGlanceTests {
    private var scenario = Scenario()

    init() throws {
        try scenario.setTarget(36)
    }

    @Test(arguments: [WidgetPage.Form.small, .lockScreen])
    mutating func `the week has its hours, its target and its days`(form: WidgetPage.Form) throws {
        scenario.addOrdinaryDays(Period(.week, containing: scenario.today).days)
        let widget = try scenario.widget(form)
        let glance = try #require(widget.glance)
        #expect(glance.name == "This week" && glance.subject == nil && glance.foot == nil)
        #expect(glance.figure == "37.5" && glance.unit == "/ 36" && glance.label == "/ 36")
        #expect(!glance.isFaint && glance.line == widget.rows.first?.week.map { .week($0) })
    }

    @Test
    mutating func `a week or a month that is off has one word and no line`() throws {
        scenario.addAllDay("Hiking", on: scenario.today.month.days)
        scenario.select("Commute", in: .commute, isSelected: false)
        for form in [WidgetPage.Form.small, .month, .roundMonth] {
            let glance = try #require(try scenario.widget(form).glance)
            #expect(glance.figure == "Off" && glance.isFaint && glance.unit == nil)
            #expect(glance.line == nil && glance.foot == nil)
        }
        #expect(try scenario.widget(.roundMonth).glance?.label == "Oct")
    }

    @Test
    func `a figure that says nothing yet steps back`() throws {
        let (week, month) = (
            try #require(try scenario.widget(.small).glance),
            try #require(try scenario.widget(.month).glance),
        )
        #expect(week.figure == "0" && week.isFaint && week.line != nil)
        #expect(month.figure == "–" && month.isFaint && month.line != nil)
    }

    @Test
    func `the medium widget has no single figure`() throws {
        #expect(try scenario.widget(.medium).glance == nil)
    }

    @Test
    mutating func `without any figure there is nothing at a glance`() throws {
        scenario.removeCalendar(Scenario.work)
        for form in WidgetPage.Form.allCases {
            #expect(try scenario.widget(form).glance == nil)
        }
    }

    @Test
    mutating func `without days on site the round month keeps hours that are certain`() throws {
        scenario.select("Commute", in: .commute, isSelected: false)
        scenario.addWork(lasting: at(8), on: [scenario.today])
        scenario.removeCalendar(Scenario.vacation)
        let widget = try scenario.widget(.roundMonth)
        #expect(widget.glance?.figure == "8" && widget.glance?.line == nil)
        #expect(widget.spoken.hasSuffix("Vacation calendar missing: Vacation"))
    }

    @Test
    func `before the first reading there are names and no figure`() throws {
        let schedule = WidgetSchedule(readingAt: scenario.time, clock: scenario.clock)
        let entry = try #require(schedule.entries.first)
        for form in [WidgetPage.Form.small, .month] {
            let widget = WidgetPage(form, at: entry, scenario.unread, .british)
            let glance = try #require(widget.glance)
            #expect(glance.figure == nil && glance.unit == nil && !glance.isFaint)
            #expect(widget.spoken == widget.rows.first?.name.spoken)
        }
    }

    @Test
    func `old figures tell their age in the small month only`() throws {
        let seen = scenario.time(on: scenario.today, at(17))
        #expect(try scenario.widget(.month, seen: seen).age?.text == "As of 12:00")
        #expect(try scenario.widget(.roundMonth, seen: seen).age == nil)
    }
}
