import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The days behind an attendance rate and behind the remaining on-site days.
struct AttendanceDayTests {
    private var scenario = Scenario()
    private let february = Month(2, of: 2_027)

    init() {
        scenario.today = Day(20, 1, 2_027)
    }

    /// Adds days with a commute, days off and days with only work to the weekdays of a month.
    ///
    /// - Returns: The weekdays of the month.
    private mutating func fill(_ month: Month, onSite: Int, off: Int, home: Int) -> [Day] {
        let days = month.days.filter(\.weekday.isWorkingDay)
        for day in days.prefix(onSite) { scenario.addCommute(on: day) }
        for day in days.dropFirst(onSite).prefix(off) {
            scenario.addAllDay("Hiking", on: day...day)
        }
        for day in days.dropFirst(onSite + off).prefix(home) {
            scenario.add("Project", on: day, at(9)..<at(12))
        }
        return days
    }

    /// Sets the on-site goal to 60 %.
    private mutating func setGoal() throws {
        let goal = try #require(OnSiteGoal(percent: 60))
        scenario.settings.setOnSiteGoal(goal, at: .now)
    }

    @Test
    mutating func `[SR-bd72cb1b3771/AK-ch49] each day of a week has its kind`() {
        let monday = Day(8, in: february)
        scenario.addOrdinaryDays(monday...monday.advanced(by: 4))
        scenario.events.removeAll { $0.title.text == "Commute" }
        scenario.addCommute(on: monday)
        let wednesday = monday.advanced(by: 2)
        scenario.addAllDay("Hiking", on: wednesday...wednesday)
        let days = scenario.attendance(of: .attendance(.week), at: monday)
        #expect(days.map(\.name).first == "Mon 8 Feb")
        #expect(days.map(\.kind) == ["On site", "Home", "Off", "Home", "Home"])
    }

    @Test
    mutating func `[SR-bd72cb1b3771/AK-pz2n] each day of a month has its kind`() {
        _ = fill(february, onSite: 2, off: 1, home: 2)
        let days = scenario.attendance(of: .attendance(.month), at: february.first)
        #expect(days.count == 20)
        #expect(days.prefix(5).map(\.kind) == ["On site", "On site", "Off", "Home", "Home"])
        #expect(days.dropFirst(5).allSatisfy { $0.kind == "Open" })
    }

    @Test
    func `[SR-bd72cb1b3771/AK-jrcz] a day without a record is neither on site, off nor at home`() {
        let days = scenario.attendance(of: .attendance(.week))
        #expect(
            days.map(\.kind) == ["Not recorded", "Not recorded", "Open", "Open", "Open"]
        )
    }

    @Test
    mutating func `[SR-bd72cb1b3771/AK-bbfk] a day off with a commute is only on site`() throws {
        scenario.addAllDay("Hiking", on: scenario.today...scenario.today)
        scenario.addCommute(on: scenario.today)
        let day = try #require(scenario.attendance(of: .attendance(.week)).dropFirst(2).first)
        #expect(day.isToday && day.kind == "On site" && day.dayOff == nil)
        #expect(day.spoken == "Wednesday, 20 January: on site")
    }

    @Test
    mutating func `[SR-6344ecbbbdb3/AK-v2t3] each weekday of the month of the goal has its kind`()
        throws
    {
        let days = fill(february, onSite: 4, off: 0, home: 4)
        scenario.today = days[10]
        try setGoal()
        let kinds = scenario.attendance(of: .remaining).map(\.kind)
        #expect(kinds.count == 20)
        #expect(kinds.prefix(4).allSatisfy { $0 == "On site" })
        #expect(kinds.dropFirst(4).prefix(4).allSatisfy { $0 == "Home" })
        #expect(kinds.dropFirst(8).prefix(2).allSatisfy { $0 == "Not recorded" })
        #expect(kinds.dropFirst(10).allSatisfy { $0 == "Open" })
    }

    @Test
    mutating func `[SR-6344ecbbbdb3/AK-n398] an all-day event at work makes no recorded day`()
        throws
    {
        let monday = Day(18, 1, 2_027)
        scenario.addAllDay("Trade fair", on: monday...monday, in: Scenario.work)
        try setGoal()
        let day = try #require(
            scenario.attendance(of: .remaining).first { $0.name == "Mon 18 Jan" }
        )
        #expect(day.kind == "Not recorded")
    }
}
