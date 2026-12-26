import HoursCore
import Testing

@testable import HoursScreen

/// What the rows of the opened week say about their days beside the hours.
struct DayRowKindTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)

    @Test
    mutating func `a day says where the work was done`() {
        scenario.addOrdinaryDays(monday...monday.advanced(by: 4))
        let rows = scenario.days()
        #expect(rows.map(\.kind) == ["Home", "On site", "On site", "On site", "Home"])
        #expect(rows.map(\.isToday) == [false, false, true, false, false])
        #expect(rows.allSatisfy { $0.hours != .nothing && $0.noEvents == nil })
    }

    @Test
    mutating func `a day off with work and a commute keeps its reason`() {
        scenario.addAllDay("Hiking", on: monday...monday.advanced(by: 1))
        scenario.addCommute(on: monday)
        scenario.add("Project", on: monday, at(8)..<at(9))
        scenario.add("Project", on: monday.advanced(by: 1), at(8)..<at(9))
        let rows = scenario.days().prefix(2)
        #expect(rows.map(\.kind) == ["On site", nil])
        #expect(rows.map(\.hours) == [.known("1"), .known("1")])
        #expect(rows.allSatisfy { $0.dayOff?.title == "Hiking" })
        #expect(
            rows.last?.spoken
                == "Tuesday, 13 October: 1 hour, Vacation, Hiking, Project from 08:00 to 09:00"
        )
    }

    @Test
    mutating func `a day with only a commute has no hours but its event`() {
        let saturday = monday.advanced(by: 5)
        scenario.addCommute(on: saturday)
        let row = scenario.days().last
        #expect(row?.weekday == "Sat" && row?.kind == nil)
        #expect(row?.hours == .nothing && row?.noEvents == nil)
        #expect(row?.spoken == "Saturday, 17 October: Train from 07:15 to 08:00 as a commute")
    }

    @Test
    mutating func `a missing vacation calendar leaves hours, events and commutes certain`() {
        scenario.select("Good Friday", in: .holidays)
        scenario.addAllDay("Good Friday", on: monday...monday, in: Scenario.holidays)
        scenario.addCommute(on: scenario.today)
        for day in [scenario.today, scenario.today.advanced(by: 1)] {
            scenario.add("Project", on: day, at(8)..<at(12))
        }
        scenario.removeCalendar(Scenario.vacation)
        let rows = scenario.days()
        #expect(rows.map(\.hours.text) == ["–", "–", "4", "4", "–"])
        #expect(rows.map(\.kind) == [nil, nil, "On site", nil, nil])
        #expect(rows.allSatisfy { $0.dayOff == nil })
        #expect(rows.first?.noEvents == "No work, no commute")
        #expect(scenario.page(of: scenario.today).events.content?.count == 2)
    }

    @Test
    mutating func `without the work calendar no day is said to be empty`() throws {
        scenario.removeCalendar(Scenario.work)
        let cause = try #require(scenario.facts.cause)
        #expect(scenario.week().days == .withheld(cause))
        let page = scenario.page(of: monday)
        #expect(page.name == "Monday, 12 October" && page.events == .withheld(cause))
        #expect(page.noEvents == nil && page.dayOff == nil)
    }

    @Test
    func `the days of a week that has not been read are on their way`() {
        let later = monday.advanced(by: 5_000)
        #expect(scenario.week(of: later).days == .waiting)
        #expect(scenario.page(of: later).events == .waiting)
    }

    @Test
    mutating func `the page of a day off gives the reason`() {
        scenario.addAllDay("Hiking", on: monday...monday)
        let page = scenario.page(of: monday)
        #expect(page.dayOff?.title == "Hiking" && page.noEvents == nil)
        #expect(page.events == .known([]))
    }
}
