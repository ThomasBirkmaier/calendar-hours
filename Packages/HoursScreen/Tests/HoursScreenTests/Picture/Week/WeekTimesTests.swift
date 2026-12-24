import HoursCore
import Testing

@testable import HoursScreen

struct WeekTimesTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)

    @Test
    mutating func `the scale has the usual hours of a day, and more when there are events`() {
        #expect(scenario.times()?.hours == 7...19)
        scenario.addOrdinaryDays(monday...monday.advanced(by: 4))
        #expect(scenario.times()?.hours == 7...19)
        scenario.add("Early", on: monday, at(5, 30)..<at(7))
        scenario.add("Late", on: monday.advanced(by: 3), at(20)..<at(21, 1))
        #expect(scenario.times()?.hours == 5...22)
        scenario.add("Commute", on: monday, at(4)..<at(5))
        #expect(scenario.times()?.hours == 4...22)
    }

    @Test
    mutating func `each weekday has a row, and a day at the weekend only with an event`() {
        #expect(scenario.times()?.days.map(\.hasRow) == Weekday.allCases.map(\.isWorkingDay))
        scenario.addCommute(on: monday.advanced(by: 5))
        #expect(scenario.times()?.days.map(\.hasRow) == Weekday.allCases.map { $0 != .sunday })
        #expect(scenario.times()?.days.count { $0.noEvents != nil } == 5)
    }

    @Test
    mutating func `a week is empty when nothing is in it and no day is off`() {
        #expect(scenario.times()?.isEmpty == true && scenario.times()?.hasEvents == false)
        scenario.addAllDay("Hiking", on: monday...monday)
        #expect(scenario.times()?.isEmpty == false && scenario.times()?.hasEvents == false)
        #expect(
            scenario.times()?.days.map(\.dayOff.first) == ["Hiking"] + [
                nil, nil, nil, nil, nil, nil,
            ]
        )
        scenario.addCommute(on: monday)
        #expect(scenario.times()?.hasEvents == true)
    }

    @Test
    mutating func `without a calendar of days off nobody knows which days are off`() {
        scenario.addAllDay("Hiking", on: monday...monday)
        scenario.add("Focus", on: monday, at(8)..<at(9))
        scenario.removeCalendar(Scenario.holidays)
        #expect(scenario.times()?.days.allSatisfy(\.dayOff.isEmpty) == true)
        #expect(scenario.times()?.days.first?.blocks.count == 1)
    }

    @Test
    func `a week that has not been read has no picture`() {
        #expect(scenario.times(of: Day(1, 6, 2_035)) == nil)
    }
}
