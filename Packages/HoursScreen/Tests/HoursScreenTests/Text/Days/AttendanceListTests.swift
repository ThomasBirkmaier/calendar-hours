import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct AttendanceListTests {
    private var scenario = Scenario()

    init() {
        scenario.addOrdinaryDays(Day(1, 9, 2_026)...Day(9, 10, 2_026))
        scenario.addAllDay("Hiking", on: Day(5, 10, 2_026)...Day(6, 10, 2_026))
    }

    @Test
    func `the days up to today and behind it have names of their own`() {
        let kinds = scenario.attendance(of: .remaining).map(\.kind)
        let passed = [
            "On site", "Home", "Off", "On site", "On site", "On site", "Home", "Not recorded",
            "Not recorded",
        ]
        #expect(kinds == passed + Array(repeating: "Nothing planned", count: 13))
    }

    @Test
    func `a day off has its reason and is spoken with it`() {
        let day = scenario.attendance(of: .attendance(.month))[2]
        #expect(day.name == "Mon 5 Oct" && day.kind == "Off" && day.dayOff?.title == "Hiking")
        #expect(day.spoken == "Monday, 5 October: off, Vacation, Hiking")
    }

    @Test
    func `the days of the goal are those of the rate of the month`() {
        for day in [scenario.today, Day(1, 9, 2_026)] {
            let days = scenario.opened(.remaining, at: day)
            #expect(days == scenario.opened(.attendance(.month), at: day))
            #expect(!scenario.attendance(of: .remaining, at: day).isEmpty)
        }
    }

    @Test
    func `the rows of the days have the letters of their weekdays`() {
        let page = scenario.attendancePage(of: .attendance(.year))
        #expect(page?.letters == ["M", "T", "W", "T", "F"])
        #expect(page?.days.content?.prefix(3).map(\.number) == ["1", "2", "5"])
    }

    @Test(arguments: [Scenario.vacation, Scenario.commute])
    mutating func `a missing calendar withholds what the days are`(calendar: String) throws {
        scenario.removeCalendar(calendar)
        let cause = try #require(scenario.facts.cause)
        let page = scenario.attendancePage(of: .attendance(.year))
        #expect(page?.days == .withheld(cause))
    }

    @Test
    mutating func `days on site from one of two commute calendars are not shown as all`() throws {
        scenario.assign(.commute, to: "Car")
        let cause = try #require(scenario.facts.cause)
        let page = scenario.attendancePage(of: .attendance(.month))
        #expect(page?.days == .withheld(cause))
    }

    @Test
    func `the days of a year that has not been read are on their way`() {
        let page = scenario.attendancePage(of: .attendance(.year), at: Day(1, 1, 2_050))
        #expect(page?.days == .waiting)
    }

    @Test
    func `[SR-6344ecbbbdb3/AK-g392] a day without a record says whether it has passed`() {
        let spoken = scenario.attendance(of: .attendance(.month)).map(\.spoken)
        #expect(spoken.contains("Monday, 12 October: not recorded"))
        #expect(spoken.contains("Thursday, 15 October: nothing planned"))
    }

    @Test
    mutating func `[SR-6344ecbbbdb3/AK-wkmw] a goal that is reached leaves nothing to plan`() throws
    {
        scenario.setGoal(60)
        // Seven of the fourteen days that it takes are there already, and Thursday stays empty.
        for day in 19...27 { scenario.addCommute(on: Day(day, 10, 2_026)) }
        let october = try #require(scenario.home(after: []).figures).month
        #expect(october.onSite?.goal == 0.6)
        #expect(october.onSite?.remaining == nil)
        let day = scenario.attendance(of: .attendance(.month)).first { $0.name == "Thu 15 Oct" }
        #expect(day?.kind == "Nothing planned")
    }
}
