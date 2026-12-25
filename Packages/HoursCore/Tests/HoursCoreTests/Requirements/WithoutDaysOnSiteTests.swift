import Foundation
import HoursCore
import Testing

@Suite("Leave out days on site without a commute title")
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
    mutating func `days on site are used as long as a title is a commute title`() {
        #expect(scenario.settings.daysOnSite == nil)
        scenario.select("Commute", in: .commute)
        #expect(scenario.settings.daysOnSite != nil)
        scenario.select("Train", in: .commute)
        scenario.select("Commute", in: .commute, isSelected: false)
        #expect(scenario.settings.daysOnSite != nil)
        scenario.select("Train", in: .commute, isSelected: false)
        #expect(scenario.settings.daysOnSite == nil)
    }

    @Test
    func `only commute titles count as the use of days on site`() {
        var others = scenario
        others.select("Commute", in: .sickness)
        others.select("Commute", in: .holidays)
        #expect(others.settings.daysOnSite == nil)
    }

    @Test
    mutating func `[SR-d8f529bfdd5e/AK-rvj6] the goal counts again with a commute title`() {
        scenario.select("Commute", in: .commute)
        scenario.select("Commute", in: .commute, isSelected: false)
        #expect(scenario.settings.daysOnSite == nil)
        #expect(scenario.settings.onSiteGoal?.percent == 60)
        scenario.select("Commute", in: .commute)
        #expect(scenario.settings.daysOnSite?.goal?.percent == 60)
    }

    @Test(arguments: Period.Unit.allCases)
    mutating func `[SR-07caefd9bcf7/AK-b42d] no period has an attendance rate`(
        unit: Period.Unit
    ) throws {
        #expect(try scenario.shows(unit, of: .monday).attendance == nil)
        #expect(try scenario.shows(unit, of: .monday).actual == "41")
        scenario.select("Commute", in: .commute)
        #expect(try scenario.shows(unit, of: .monday).attendance == "40")
        #expect(try scenario.shows(unit, of: .monday).actual == "40")
    }

    @Test
    mutating func `[SR-07caefd9bcf7/AK-rz93] a goal that is set needs no days`() throws {
        #expect(try remainingDays() == nil)
        scenario.select("Commute", in: .commute)
        #expect(try remainingDays() == 7)
    }

    @Test
    mutating func `[SR-07caefd9bcf7/AK-tdjk] no day is on site or at home`() throws {
        let days = Day.monday ... .friday
        let attendance = try days.map { try scenario.record(of: $0).attendance }
        #expect(attendance == [nil, nil, nil, nil, nil])
        #expect(try scenario.record(of: .tuesday).actual == .hours(8))
        #expect(try scenario.record(of: .thursday).dayOff?.reason == .vacation)
        scenario.select("Commute", in: .commute)
        #expect(try scenario.record(of: .tuesday).attendance == .atHome)
    }

    private func remainingDays() throws -> Int? {
        let goal = try #require(scenario.settings.onSiteGoal)
        return scenario.evaluation(of: Month.january2027.days)
            .remainingDays(in: .january2027, goal: goal, today: .monday)
    }
}
