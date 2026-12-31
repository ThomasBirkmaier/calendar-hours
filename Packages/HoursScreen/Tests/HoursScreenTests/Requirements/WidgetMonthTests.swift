import HoursCore
import Testing

@testable import HoursScreen

/// The small widget of the current month.
struct WidgetMonthTests {
    private var scenario = Scenario()
    private let october = Month(10, of: 2_026)

    /// Records 152.8 hours in October, of which 151.2 are to be worked.
    private mutating func addHours() throws {
        try scenario.setTarget(36)
        scenario.addAllDay("Hiking", on: Day(30, 10, 2_026)...Day(30, 10, 2_026))
        scenario.add("Project", on: Day(1, 10, 2_026), 0..<at(152, 48))
    }

    /// Returns what the widget shows at a glance.
    private func glance() throws -> WidgetPage.Glance {
        try #require(try scenario.widget(.month).glance)
    }

    @Test
    mutating func `[SR-cc5ab188a503/AK-qhvp] the rate of the month`() throws {
        scenario.setGoal(50)
        scenario.record(october, onSite: 12, atHome: 8)
        let glance = try glance()
        #expect(glance.name == "October" && glance.subject == "on site")
        #expect(glance.figure == "60%" && !glance.isFaint && glance.unit == nil)
        #expect(glance.foot == nil && glance.label == nil)
        guard case .onSite(let line) = glance.line else { throw CancellationError() }
        #expect(line.rate.part == 0.6 && line.goal == 0.5)
        #expect(try scenario.widget(.month).spoken == "October: 60 percent on site")
    }

    @Test
    mutating func `[SR-cc5ab188a503/AK-tcv3] the days that the goal still needs`() throws {
        scenario.setGoal(60)
        scenario.record(october, onSite: 13, atHome: 7)
        #expect(try glance().foot == "1 more day")
    }

    @Test
    mutating func `the days that remain are always spoken, also when the age stands there`()
        throws
    {
        scenario.setGoal(60)
        scenario.record(october, onSite: 13, atHome: 7)
        let sentence = "October: 65 percent on site, 1 more day on site needed"
        #expect(try scenario.widget(.month).spoken == sentence)
        let old = try scenario.widget(.month, seen: scenario.time(on: scenario.today, at(17)))
        #expect(old.spoken == sentence + ". As of 12:00")
    }

    @Test
    mutating func `[SR-cc5ab188a503/AK-k3gs] without days on site the hours`() throws {
        try addHours()
        scenario.assign(nil, to: Scenario.commute)
        let glance = try glance()
        #expect(glance.name == "October" && glance.subject == nil && glance.figure == "152.8")
        #expect(glance.unit == "h" && glance.foot == "Target 151.2")
        guard case .hours(let line) = glance.line else { throw CancellationError() }
        #expect(line.target == 0.94 && line.filled > 0.94)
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

    @Test
    mutating func `[SR-cc5ab188a503/AK-q973] VoiceOver speaks the hours`() throws {
        try addHours()
        scenario.assign(nil, to: Scenario.commute)
        let spoken = "October: actual 152.8 hours, target 151.2 hours"
        #expect(try scenario.widget(.month).spoken == spoken)
    }
}
