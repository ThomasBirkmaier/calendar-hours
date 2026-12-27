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

    @Test(arguments: [WidgetPage.Form.small, .lockScreen])
    mutating func `a week without a target keeps its days`(form: WidgetPage.Form) throws {
        scenario.addOrdinaryDays(Period(.week, containing: scenario.today).days)
        scenario.removeCalendar(Scenario.vacation)
        let glance = try #require(try scenario.widget(form).glance)
        #expect(glance.figure == "37.5" && glance.unit == "h" && glance.label == "h")
        guard case .week(let line) = glance.line else { throw CancellationError() }
        #expect(line.blocks.count == 5 && line.target == nil)
    }

    @Test
    mutating func `a week or a month that is off has one word`() throws {
        scenario.addAllDay("Hiking", on: scenario.today.month.days)
        scenario.assign(nil, to: Scenario.commute)
        for form in [WidgetPage.Form.small, .lockScreen, .month, .roundMonth] {
            let glance = try #require(try scenario.widget(form).glance)
            #expect(glance.figure == "Off" && glance.isFaint && glance.unit == nil)
            #expect(glance.foot == nil)
        }
        #expect(try scenario.widget(.roundMonth).glance?.label == "Oct")
    }

    @Test
    mutating func `a month off has an empty rail everywhere, and a week off no line`() throws {
        scenario.addAllDay("Hiking", on: scenario.today.month.days)
        scenario.assign(nil, to: Scenario.commute)
        let empty = HoursLine(filled: 0, target: nil)
        #expect(scenario.row(.month).line == empty)
        #expect(try scenario.widget(.medium).rows[1].line == empty)
        for form in [WidgetPage.Form.month, .roundMonth] {
            #expect(try scenario.widget(form).glance?.line == .hours(empty))
        }
        #expect(try scenario.widget(.small).glance?.line == nil)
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

    @Test(arguments: [WidgetPage.Form.medium, .large])
    func `a widget with several rows has no single figure`(form: WidgetPage.Form) throws {
        #expect(try scenario.widget(form).glance == nil)
        #expect(try !scenario.widget(form).rows.isEmpty)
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
        scenario.assign(nil, to: Scenario.commute)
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
    mutating func `in the small month the age takes the place of the last words`() throws {
        scenario.setGoal(60)
        let seen = scenario.time(on: scenario.today, at(17))
        for last in ["8 more days", "Target 158.4"] {
            #expect(try scenario.widget(.month).glance?.foot == last)
            let old = try scenario.widget(.month, seen: seen)
            #expect(old.age?.text == "As of 12:00" && old.glance?.foot == nil)
            #expect(try scenario.widget(.roundMonth, seen: seen).age == nil)
            scenario.assign(nil, to: Scenario.commute)
        }
    }

    @Test
    mutating func `the bar of a month alone has no mark of today`() throws {
        scenario.assign(nil, to: Scenario.commute)
        for form in [WidgetPage.Form.month, .roundMonth] {
            let row = try #require(try scenario.widget(form).rows.first)
            #expect(row.line?.target != nil && row.upToToday == nil)
        }
        #expect(try scenario.widget(.medium).rows[1].upToToday != nil)
    }

    @Test
    mutating func `without days on site all targets below each other stand in one place`() throws {
        scenario.addWork(lasting: at(8), on: [scenario.today])
        scenario.assign(nil, to: Scenario.commute)
        let rows = try scenario.widget(.medium).rows
        let targets = [rows.first?.week?.target] + rows.dropFirst().map { $0.line?.target }
        #expect(targets == Array(repeating: Design.HoursLine.target, count: 3))
        // The month has the same line in a widget of its own.
        for form in [WidgetPage.Form.month, .roundMonth] {
            let line = try #require(rows.last { $0.id == .month }?.line)
            #expect(try scenario.widget(form).glance?.line == .hours(line))
        }
    }
}
