import Foundation
import HoursCore
import Testing

@Suite("Leave out days on site without a commute calendar")
struct WithoutDaysOnSiteTests {
    private var scenario = Scenario()

    init() throws {
        let goal = OnSiteGoal(percent: 60)
        scenario.settings.setOnSiteGoal(try #require(goal), at: .now)
        scenario.addCommute(on: [.monday])
        scenario.addWork(on: .monday ... .friday)
        scenario.addAllDay("Away", on: .thursday ... .thursday)
    }

    @Test
    mutating func `days on site are used as long as a calendar has the role`() {
        #expect(scenario.settings.daysOnSite == nil)
        scenario.assign(.commute, to: Scenario.commute)
        #expect(scenario.settings.daysOnSite != nil)
        scenario.assign(.commute, to: Scenario.household)
        scenario.assign(nil, to: Scenario.commute)
        #expect(scenario.settings.daysOnSite != nil)
        scenario.assign(nil, to: Scenario.household)
        #expect(scenario.settings.daysOnSite == nil)
    }

    @Test(arguments: CalendarRole.allCases)
    mutating func `only the role commute counts as the use of days on site`(role: CalendarRole) {
        scenario.assign(role, to: Scenario.commute)
        #expect((scenario.settings.daysOnSite != nil) == (role == .commute))
    }

    @Test
    mutating func `a calendar that is missing on this device still says that they are used`() {
        scenario.assign(.commute, to: Scenario.commute)
        scenario.removeCalendar(Scenario.commute)
        #expect(scenario.settings.daysOnSite != nil)
    }

    @Test
    mutating func `[SR-d8f529bfdd5e/AK-rvj6] the goal counts again with a commute calendar`() {
        scenario.assign(.commute, to: Scenario.commute)
        scenario.assign(nil, to: Scenario.commute)
        #expect(scenario.settings.daysOnSite == nil)
        #expect(scenario.settings.onSiteGoal?.percent == 60)
        scenario.assign(.commute, to: Scenario.commute)
        #expect(scenario.settings.daysOnSite?.goal?.percent == 60)
    }

    @Test(arguments: Period.Unit.allCases)
    mutating func `[SR-07caefd9bcf7/AK-b42d] no period has an attendance rate`(
        unit: Period.Unit
    ) throws {
        #expect(try scenario.shows(unit, of: .monday).attendance == nil)
        #expect(try scenario.shows(unit, of: .monday).actual == "40")
        scenario.assign(.commute, to: Scenario.commute)
        #expect(try scenario.shows(unit, of: .monday).attendance == "40")
        #expect(try scenario.shows(unit, of: .monday).actual == "40")
    }

    @Test
    mutating func `[SR-07caefd9bcf7/AK-rz93] a goal that is set needs no days`() throws {
        #expect(try remainingDays() == nil)
        scenario.assign(.commute, to: Scenario.commute)
        #expect(try remainingDays() == 7)
    }

    @Test
    mutating func `[SR-07caefd9bcf7/AK-tdjk] no day is on site or at home`() throws {
        let days = Day.monday ... .friday
        let attendance = try days.map { try scenario.record(of: $0).attendance }
        #expect(attendance == [nil, nil, nil, nil, nil])
        #expect(try scenario.record(of: .tuesday).actual == .hours(8))
        #expect(try scenario.record(of: .thursday).dayOff?.reason == .vacation)
        scenario.assign(.commute, to: Scenario.commute)
        #expect(try scenario.record(of: .tuesday).attendance == .atHome)
    }

    private func remainingDays() throws -> Int? {
        let goal = try #require(scenario.settings.onSiteGoal)
        return scenario.evaluation(of: Month.january2027.days)
            .remainingDays(in: .january2027, goal: goal, today: .monday)
    }
}
