import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The days of the opened week.
struct DayRowTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)

    private var hours: [String] { scenario.days().compactMap(\.hours.text) }

    @Test
    mutating func `[SR-1c33d6fc41d7/AK-shnm] each day has its hours`() {
        scenario.add("Project", on: monday, at(9)..<at(12))
        scenario.add("Project", on: monday.advanced(by: 1), at(13)..<at(15, 30))
        #expect(scenario.days().map(\.weekday) == ["Mon", "Tue", "Wed", "Thu", "Fri"])
        #expect(hours == ["3", "2.5", "–", "–", "–"])
    }

    @Test
    mutating func `[SR-1c33d6fc41d7/AK-tgm3] work over midnight counts on both days`() {
        scenario.add("Release", on: monday, at(22)..<at(26))
        #expect(hours.prefix(2) == ["2", "2"])
    }

    @Test
    mutating func `[SR-1c33d6fc41d7/AK-y1n9] a Saturday with work has a row`() {
        scenario.add("Project", on: monday.advanced(by: 5), at(10)..<at(11))
        let row = scenario.days().last
        #expect(row?.weekday == "Sat" && row?.number == "17" && row?.hours == .known("1"))
    }

    @Test
    mutating func `[SR-1c33d6fc41d7/AK-bxrw] a quarter of an hour is exact`() {
        scenario.add("Project", on: monday, at(9)..<at(15, 15))
        #expect(hours.first == "6.25")
        #expect(scenario.days().first?.spoken.contains(": 6.25 hours, ") == true)
    }

    @Test
    mutating func `[SR-1c33d6fc41d7/AK-ry45] ten minutes have two decimal places`() {
        scenario.add("Project", on: monday, at(9)..<at(9, 10))
        #expect(hours.first == "0.17")
    }

    @Test
    mutating func `[SR-1c33d6fc41d7/AK-y7t2] 18 seconds round up to a hundredth`() {
        let nine = scenario.clock.start(of: monday) + 32_400
        scenario.events = [
            .init(
                calendar: .init(Scenario.work),
                title: .init("Project"),
                time: .init(from: nine, to: nine + 18),
            )
        ]
        #expect(hours.first == "0.01")
    }

    @Test
    func `[SR-2c058470ca47/AK-fx1f] a day without an event says so`() {
        let row = scenario.days().first
        #expect(row?.noEvents == "No work, no commute")
        #expect(row?.kind == nil && row?.dayOff == nil)
        #expect(row?.spoken == "Monday, 12 October: no work, no commute")
        #expect(scenario.page(of: monday).noEvents == "No work, no commute")
    }

    @Test
    mutating func `[SR-2c058470ca47/AK-dxd9] without a commute calendar only the work is said`() {
        scenario.removeCalendar(Scenario.commute)
        let row = scenario.days().first
        #expect(row?.noEvents == "No work" && row?.spoken == "Monday, 12 October: no work")
        #expect(scenario.page(of: monday).noEvents == "No work")
    }

    @Test
    mutating func `[SR-9ff76a83f7a6/AK-hc5k] a day of vacation has its reason`() {
        scenario.addAllDay("Hiking", on: monday...monday)
        let row = scenario.days().first
        #expect(row?.dayOff?.title == "Hiking" && row?.dayOff?.kind == "Vacation")
        #expect(row?.hours == .nothing && row?.kind == nil && row?.noEvents == nil)
    }

    @Test
    mutating func `[SR-1c33d6fc41d7/AK-c22y] an empty day has no number`() {
        scenario.add("Project", on: monday, at(9)..<at(12))
        #expect(scenario.days()[2].weekday == "Wed" && hours[2] == "–")
    }

    @Test
    mutating func `[SR-1c33d6fc41d7/AK-w5b2] an empty weekend has no rows`() {
        scenario.add("Project", on: monday, at(9)..<at(12))
        #expect(scenario.days().map(\.weekday) == ["Mon", "Tue", "Wed", "Thu", "Fri"])
    }
}
