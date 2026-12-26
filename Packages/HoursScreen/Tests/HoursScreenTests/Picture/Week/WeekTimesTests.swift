import HoursCore
import Testing

@testable import HoursScreen

struct WeekTimesTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)

    /// From when to when the times of day go on a scale that has eight hours of its own.
    private var hours: ClosedRange<Double>? { scenario.times()?.hours(besides: 9...17) }

    @Test
    mutating func `the scale has the usual hours of a day, and more when there are events`() {
        #expect(hours == 9...17)
        scenario.add("Focus", on: monday, at(9)..<at(17))
        #expect(hours == 9...17)
        scenario.add("Early", on: monday, at(5, 30)..<at(7))
        scenario.add("Late", on: monday.advanced(by: 3), at(20)..<at(21, 1))
        #expect(hours == 5...22)
        scenario.add("Train", on: monday, at(4)..<at(5), in: Scenario.commute)
        #expect(hours == 4...22)
    }

    @Test
    mutating func `each weekday has a row, and a day at the weekend only with an event`() {
        #expect(scenario.times()?.days.map(\.hasRow) == Weekday.allCases.map(\.isWorkingDay))
        scenario.addCommute(on: monday.advanced(by: 5))
        #expect(scenario.times()?.days.map(\.hasRow) == Weekday.allCases.map { $0 != .sunday })
        #expect(scenario.times()?.days.count { !$0.noEvents.isEmpty } == 5)
    }

    @Test
    mutating func `a day without an event says so in every form, and names a commute if it can`() {
        #expect(scenario.times()?.days[0].noEvents == ["No work, no commute", "No events"])
        scenario.removeCalendar(Scenario.commute)
        #expect(scenario.times()?.days[0].noEvents == ["No work"])
        scenario.assign(nil, to: Scenario.commute)
        #expect(scenario.times()?.days[0].noEvents == ["No work"])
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

    /// The note below the line says so for all of them, and otherwise each row does.
    @Test
    mutating func `a week is empty exactly when its note says that it holds nothing`() {
        scenario.add("Reminder", on: monday, at(8)..<at(8))
        #expect(scenario.times()?.isEmpty == false && scenario.week().note == nil)
        scenario.events = []
        scenario.removeCalendar(Scenario.holidays)
        #expect(scenario.times()?.isEmpty == false && scenario.week().note != nil)
    }

    @Test
    mutating func `a day off takes the time of a working day by the weekly target`() throws {
        #expect(scenario.times()?.workingDay == 8)
        try scenario.setTarget(0)
        #expect(scenario.times()?.workingDay == 8)
        try scenario.setTarget(36)
        #expect(scenario.times().map { abs($0.workingDay - 7.2) < 0.001 } == true)
        // October begins on a Thursday, so 36 hours count for three days and 20 for two.
        try scenario.setTarget(20, from: Month(10, of: 2_026))
        let first = scenario.times(of: Day(1, 10, 2_026))
        #expect(first.map { abs($0.workingDay - 5.92) < 0.001 } == true)
        scenario.access = .denied
        #expect(scenario.times() == nil)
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
