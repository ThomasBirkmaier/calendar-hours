import HoursCore
import Testing

@testable import HoursScreen

/// The small and the round widget of the current month.
struct WidgetMonthTests {
    private static let forms = [WidgetPage.Form.month, .roundMonth]

    private var scenario = Scenario()
    private let october = Month(10, of: 2_026)

    /// Records 152.8 hours in October, of which 151.2 are to be worked.
    private mutating func addHours() throws {
        try scenario.setTarget(36)
        scenario.addAllDay("Hiking", on: Day(30, 10, 2_026)...Day(30, 10, 2_026))
        scenario.add("Project", on: Day(1, 10, 2_026), 0..<at(152, 48))
    }

    /// Returns what a widget shows at a glance.
    private func glance(_ form: WidgetPage.Form) throws -> WidgetPage.Glance {
        try #require(try scenario.widget(form).glance)
    }

    @Test(arguments: forms)
    mutating func `[SR-cc5ab188a503/AK-qhvp] the rate of the month`(form: WidgetPage.Form) throws {
        scenario.setGoal(50)
        scenario.record(october, onSite: 12, atHome: 8)
        let glance = try glance(form)
        #expect(glance.name == "October" && glance.subject == "on site")
        #expect(glance.figure == "60%" && !glance.isFaint && glance.unit == nil)
        #expect(glance.foot == nil && glance.label == "on site")
        guard case .onSite(let line) = glance.line else { throw CancellationError() }
        #expect(line.rate.part == 0.6 && line.goal == 0.5)
        #expect(try scenario.widget(form).spoken == "October: 60 percent on site")
    }

    @Test
    mutating func `[SR-cc5ab188a503/AK-tcv3] the days that the goal still needs`() throws {
        scenario.setGoal(60)
        scenario.record(october, onSite: 13, atHome: 7)
        #expect(try glance(.month).foot == "1 more day")
    }

    @Test(arguments: forms)
    mutating func `the days that remain are always spoken, also when the age stands there`(
        form: WidgetPage.Form
    ) throws {
        scenario.setGoal(60)
        scenario.record(october, onSite: 13, atHome: 7)
        let sentence = "October: 65 percent on site, 1 more day on site needed"
        #expect(try scenario.widget(form).spoken == sentence)
        let old = try scenario.widget(form, seen: scenario.time(on: scenario.today, at(17)))
        #expect(old.spoken == sentence + (form == .month ? ". As of 12:00" : ""))
    }

    @Test
    mutating func `[SR-cc5ab188a503/AK-k3gs] without days on site the hours`() throws {
        try addHours()
        scenario.assign(nil, to: Scenario.commute)
        let glance = try glance(.month)
        #expect(glance.name == "October" && glance.subject == nil && glance.figure == "152.8")
        #expect(glance.unit == "h" && glance.foot == "Target 151.2")
        guard case .hours(let line) = glance.line else { throw CancellationError() }
        #expect(line.target == 0.94 && line.filled > 0.94)
    }

    @Test
    mutating func `[SR-cc5ab188a503/AK-q63z] the round widget has whole hours`() throws {
        try addHours()
        scenario.assign(nil, to: Scenario.commute)
        let glance = try glance(.roundMonth)
        #expect(glance.figure == "153" && glance.label == "Oct")
    }

    @Test(arguments: [
        (at(0, 25), "0.4"), (at(9, 54), "9.9"), (at(9, 58), "10"), (at(10, 24), "10"),
    ])
    mutating func `[SR-cc5ab188a503/AK-bgfd] below ten hours the round widget has a decimal place`(
        minutes: Int,
        text: String,
    ) throws {
        scenario.addWork(lasting: minutes, on: [scenario.today])
        scenario.assign(nil, to: Scenario.commute)
        let glance = try glance(.roundMonth)
        #expect(glance.figure == text && !glance.isFaint)
    }

    @Test
    mutating func `[SR-cc5ab188a503/AK-p87r] without a vacation calendar the hours stay`() throws {
        try addHours()
        scenario.removeCalendar(Scenario.vacation)
        let widget = try scenario.widget(.month)
        #expect(widget.glance?.figure == "152.8" && widget.glance?.unit == "h")
        #expect(widget.glance?.subject == nil && widget.glance?.line == nil)
        #expect(widget.glance?.foot == nil && widget.note?.short == "Calendar missing")
        let words = "October: actual 152.8 hours. Vacation calendar missing: Vacation"
        #expect(widget.spoken == words)
    }

    @Test
    mutating func `[SR-cc5ab188a503/AK-szsx] without a commute calendar the target stays`() throws {
        try addHours()
        scenario.removeCalendar(Scenario.commute)
        let widget = try scenario.widget(.month)
        #expect(widget.glance?.figure == "152.8" && widget.glance?.unit == "/ 151.2")
        #expect(widget.glance?.subject == nil && widget.glance?.line != nil)
        #expect(widget.glance?.foot == nil && widget.note?.short == "Calendar missing")
        let words = "October: actual 152.8 hours, target 151.2 hours."
        #expect(widget.spoken == "\(words) Commute calendar missing: Commute")
    }

    @Test(arguments: [Scenario.vacation, Scenario.commute])
    mutating func `[SR-cc5ab188a503/AK-kgp1] the round widget then has only the cause`(
        calendar: String
    ) throws {
        try addHours()
        scenario.removeCalendar(calendar)
        let widget = try scenario.widget(.roundMonth)
        #expect(widget.glance == nil && widget.rows.isEmpty)
        #expect(widget.note?.short == "Calendar missing" && widget.text == "Calendar missing")
        #expect(widget.spoken == "\(calendar) calendar missing: \(calendar)")
    }

    @Test(arguments: forms)
    mutating func `[SR-cc5ab188a503/AK-q973] VoiceOver speaks the hours`(form: WidgetPage.Form)
        throws
    {
        try addHours()
        scenario.assign(nil, to: Scenario.commute)
        let spoken = "October: actual 152.8 hours, target 151.2 hours"
        #expect(try scenario.widget(form).spoken == spoken)
    }
}
