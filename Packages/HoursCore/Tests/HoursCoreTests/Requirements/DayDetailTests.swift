import Foundation
import HoursCore
import Testing

@Suite("Open a number down to the hours and events of a day")
struct DayDetailTests {
    private var scenario = Scenario()

    init() {
        scenario.select("Office commute", in: .commute)
    }

    @Test
    mutating func `[SR-1c33d6fc41d7/AK-shnm] each day has its hours`() throws {
        scenario.add("Project", on: .monday, at(9)..<at(12))
        scenario.add("Project", on: .tuesday, at(13)..<at(15, 30))
        #expect(try hours(on: .monday, .tuesday) == ["3 h 0 min", "2 h 30 min"])
    }

    @Test
    mutating func `[SR-1c33d6fc41d7/AK-tgm3] an event over midnight has a part on both days`()
        throws
    {
        scenario.add("Release", on: .monday, at(22)..<at(26))
        #expect(try hours(on: .monday, .tuesday) == ["2 h 0 min", "2 h 0 min"])
    }

    @Test
    mutating func `[SR-1c33d6fc41d7/AK-y1n9] a Saturday has its hours`() throws {
        scenario.add("Project", on: .saturday, at(10)..<at(11))
        #expect(try hours(on: .saturday) == ["1 h 0 min"])
    }

    @Test
    func `the hours of a day have the digits of the region`() {
        let format = HoursFormat(locale: Locale(identifier: "ar_EG"))
        #expect(format.hoursAndMinutes(.seconds(8_100)) == "٢ h ١٥ min")
    }

    @Test
    func `half a minute rounds up`() {
        #expect(HoursFormat.english.hoursAndMinutes(.seconds(3_569)) == "0 h 59 min")
        #expect(HoursFormat.english.hoursAndMinutes(.seconds(3_570)) == "1 h 0 min")
    }

    @Test
    mutating func `[SR-2c058470ca47/AK-mdbf] a day has its events in the order of their times`()
        throws
    {
        scenario.add("Review", on: .monday, at(13)..<at(14))
        scenario.add("Project work", on: .monday, at(8)..<at(12))
        let events = try scenario.record(of: .monday).events
        #expect(events.map(\.title.text) == ["Project work", "Review"])
        #expect(events.map(\.time) == [time(on: .monday, 8, 12), time(on: .monday, 13, 14)])
    }

    @Test
    mutating func `events at the same time are in the order of their titles`() throws {
        for title in ["Review", "Planning", "Interview"] {
            scenario.add(title, on: .monday, at(13)..<at(14))
        }
        let titles = try scenario.record(of: .monday).events.map(\.title.text)
        #expect(titles == ["Interview", "Planning", "Review"])
    }

    @Test
    mutating func `[SR-2c058470ca47/AK-v5fn] a commute is among the events and marked`() throws {
        scenario.add("Office commute", on: .monday, at(7)..<at(8))
        scenario.add("Project work", on: .monday, at(8)..<at(12))
        #expect(try scenario.record(of: .monday).events.map(\.isCommute) == [true, false])
    }

    @Test
    mutating func `[SR-2c058470ca47/AK-gr3p] an event over midnight keeps its times`() throws {
        scenario.add("Release", on: .monday, at(22)..<at(26))
        let events = try scenario.record(of: .tuesday).events
        #expect(events.map(\.time) == [time(on: .monday, 22, 26)])
    }

    @Test
    func `[SR-2c058470ca47/AK-f15s] an ordinary day without an event has nothing`() throws {
        let monday = try scenario.record(of: .monday)
        #expect(monday.events.isEmpty)
        #expect(monday.dayOff == nil)
    }

    private func hours(on days: Day...) throws -> [String] {
        try days.map { try HoursFormat.english.hoursAndMinutes(scenario.record(of: $0).actual) }
    }

    private func time(on day: Day, _ start: Int, _ end: Int) -> DateInterval {
        let midnight = scenario.clock.start(of: day)
        return DateInterval(
            start: midnight.addingTimeInterval(Double(start) * 3_600),
            end: midnight.addingTimeInterval(Double(end) * 3_600),
        )
    }
}
