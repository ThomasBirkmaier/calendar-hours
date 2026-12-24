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
    func `the days have the kinds with which the goal counts`() throws {
        let goal = try #require(OnSiteGoal(percent: 60))
        let evaluation = try #require(scenario.reading.evaluation)
        let october = Month(10, of: 2_026)
        let outlook = evaluation.outlook(of: october, goal: goal, today: scenario.today)
        let counted = try #require(outlook).weekdays.sorted { $0.key < $1.key }
            .map { _, kind in
                switch kind {
                case .recorded(.onSite): "On site"
                case .recorded(.atHome): "Home"
                case .recorded(.dayOff): "Off"
                case .open: "Open"
                case .notRecorded: "Not recorded"
                }
            }
        #expect(scenario.attendance(of: .remaining).map(\.kind) == counted)
        #expect(Set(counted).count == 5)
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
        #expect(months[11].spoken == "December: no recorded days")
        #expect(months[8].step == .visit(week: Weeks.number(of: Day(3, 9, 2_026))))
        #expect([.week, .month].allSatisfy { scenario.rates(of: $0) == .nothing })
    }

    @Test
    mutating func `a missing vacation calendar withholds what the days are`() throws {
        scenario.removeCalendar(Scenario.vacation)
        let cause = try #require(scenario.facts.cause)
        #expect(
            scenario.breakdown(of: .attendance(.year))
                == .attendance(days: .withheld(cause), months: .withheld(cause))
        )
    }

    @Test
    func `the days of a year that has not been read are on their way`() {
        #expect(
            scenario.breakdown(of: .attendance(.year), at: Day(1, 1, 2_050))
                == .attendance(days: .waiting, months: .waiting)
        )
    }
}
