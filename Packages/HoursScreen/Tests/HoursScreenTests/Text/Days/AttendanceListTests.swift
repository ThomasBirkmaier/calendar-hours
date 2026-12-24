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
            let days = scenario.breakdown(of: .remaining, at: day)
            #expect(days == scenario.breakdown(of: .attendance(.month), at: day))
            #expect(!scenario.attendance(of: .remaining, at: day).isEmpty)
        }
    }

    @Test
    func `a year has the rates of its months as well`() {
        let months = scenario.rates(of: .year).content ?? []
        #expect(
            months.map(\.value.text) == Array(repeating: "–", count: 8) + ["64", "71", "–", "–"]
        )
        #expect(months[8].spoken == "September: 64 percent on site")
        #expect(months[11].spoken == "December: no days yet")
        #expect(months[7].spoken == "August: no recorded days")
        #expect(months[8].step == .visit(week: Weeks.number(of: Day(3, 9, 2_026))))
        #expect([.week, .month].allSatisfy { scenario.rates(of: $0) == .nothing })
    }

    @Test
    mutating func `a missing vacation calendar withholds what the days are`() throws {
        scenario.removeCalendar(Scenario.vacation)
        let cause = try #require(scenario.facts.cause)
        let page = scenario.attendancePage(of: .attendance(.year))
        #expect(page?.days == .withheld(cause) && page?.months == .withheld(cause))
    }

    @Test
    func `the days of a year that has not been read are on their way`() {
        let page = scenario.attendancePage(of: .attendance(.year), at: Day(1, 1, 2_050))
        #expect(page?.days == .waiting && page?.months == .waiting)
    }
}
