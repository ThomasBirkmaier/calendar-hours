import HoursCore
import Testing

@testable import HoursScreen

/// The word that stands in the place of the hours when a period is off as a whole.
struct PeriodOffTests {
    private var scenario = Scenario()
    private let monday = Day(11, 1, 2_027)

    private var days: ClosedRange<Day> { monday...monday.advanced(by: 4) }

    init() {
        scenario.today = Day(13, 1, 2_027)
    }

    @Test
    mutating func `[SR-37fd60dba474/AK-y8gd] a week off shows a word and no hours`() throws {
        try scenario.setTarget(40)
        scenario.addAllDay("Hiking", on: days)
        let hours = scenario.week().hours
        #expect(hours.text == "Off" && hours.behindActual == nil)
        #expect(hours.actual == .nothing && hours.target == .nothing)
        #expect(hours.spoken == "This week, 11 to 17 January: off")
    }

    @Test
    mutating func `[SR-37fd60dba474/AK-c1gc] a week off needs no target`() {
        scenario.addAllDay("Hiking", on: days)
        #expect(scenario.week().hours.text == "Off")
    }

    @Test
    mutating func `[SR-37fd60dba474/AK-gt9d] work in a week off brings the hours back`() throws {
        try scenario.setTarget(40)
        scenario.addAllDay("Hiking", on: days)
        scenario.add("Project", on: scenario.today, at(9)..<at(11))
        let hours = scenario.week().hours
        #expect(hours.text == "2" && hours.behindActual == "/ 0")
    }

    @Test
    mutating func `[SR-37fd60dba474/AK-g2t0] a week with a working day is not off`() throws {
        try scenario.setTarget(40)
        scenario.addAllDay("Hiking", on: monday...monday.advanced(by: 3))
        let hours = scenario.week().hours
        #expect(hours.text == "0" && hours.behindActual == "/ 8")
    }

    @Test
    mutating func `[SR-37fd60dba474/AK-gkj5] a month can be off as well`() throws {
        try scenario.setTarget(40)
        scenario.addAllDay("Hiking", on: scenario.today.month.days)
        let hours = scenario.row(.month).hours
        #expect(hours.text == "Off" && hours.spoken == "January: off")
        #expect(scenario.row(.year).hours.text == "0")
    }

    @Test
    mutating func `[SR-37fd60dba474/AK-ysdv] a year can be off as well`() throws {
        try scenario.setTarget(40)
        let year = Period(.year, containing: scenario.today)
        scenario.addAllDay("Hiking", on: year.days)
        #expect(scenario.row(.year).hours.text == "Off")
        scenario.add("Project", on: year.days.upperBound, at(9)..<at(11))
        #expect(scenario.row(.year).hours.text == "2")
    }

    @Test
    mutating func `a missing commute calendar leaves a period that is off as it is`() {
        let year = Period(.year, containing: scenario.today)
        scenario.addAllDay("Hiking", on: year.days)
        scenario.assign(.commute, to: "Car")
        #expect(scenario.facts.cause != nil)
        let hours = [
            scenario.week().hours, scenario.row(.month).hours, scenario.row(.year).hours,
        ]
        #expect(hours.allSatisfy { $0.text == "Off" && $0.target == .nothing })
        #expect(
            hours.map(\.spoken) == [
                "This week, 11 to 17 January: off", "January: off", "2027: off",
            ]
        )
    }

    @Test
    mutating func `[SR-37fd60dba474/AK-vwgj] a widget says that the week is off`() throws {
        scenario.addAllDay("Hiking", on: days)
        for form in [WidgetPage.Form.small, .medium, .rectangle, .lockScreen] {
            let week = try #require(scenario.widget(form).rows.first)
            #expect(week.hours.text == "Off" && week.week == nil)
        }
        #expect(try scenario.widget(.lockScreen).text == "This week Off")
        let large = try scenario.widget(.large)
        #expect(large.glass?.hours.text == "Off" && large.weeks.first?.line == nil)
    }
}
