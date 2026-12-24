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
        #expect(try hours(on: .monday, .tuesday) == ["3", "2.5"])
    }

    @Test
    mutating func `[SR-1c33d6fc41d7/AK-tgm3] an event over midnight has a part on both days`()
        throws
    {
        scenario.add("Release", on: .monday, at(22)..<at(26))
        #expect(try hours(on: .monday, .tuesday) == ["2", "2"])
    }

    @Test
    mutating func `[SR-1c33d6fc41d7/AK-y1n9] a Saturday has its hours`() throws {
        scenario.add("Project", on: .saturday, at(10)..<at(11))
        #expect(try hours(on: .saturday) == ["1"])
    }

    @Test
    mutating func `[SR-1c33d6fc41d7/AK-ry45] ten minutes have two decimal places`() throws {
        scenario.add("Project", on: .monday, at(9)..<at(9, 10))
        #expect(try hours(on: .monday) == ["0.17"])
    }

    @Test(arguments: [(17, "0"), (18, "0.01")])
    mutating func `[SR-1c33d6fc41d7/AK-y7t2] half a hundredth rounds up`(
        seconds: Int,
        text: String,
    ) throws {
        let start = scenario.clock.start(of: .monday).addingTimeInterval(9 * 3_600)
        let time = CalendarEvent.Time(from: start, to: start.addingTimeInterval(Double(seconds)))
        scenario.events = [
            .init(calendar: Scenario.work, title: EventTitle("Project"), time: time)
        ]
        #expect(try hours(on: .monday) == [text])
    }

    @Test
    mutating func `[SR-1c33d6fc41d7/AK-d6hm] [SR-1c33d6fc41d7/AK-mxjx] a later week has its days`()
        throws
    {
        let days = [Day(10, in: .february2027), Day(11, in: .february2027)]
        scenario.add("Project", on: days[0], at(9)..<at(17))
        scenario.add("Project", on: days[1], at(9)..<at(15, 15))
        let evaluation = scenario.evaluation(of: Period(.week, containing: days[0]).days)
        let hours = try days.map { day in
            let record = try #require(evaluation.record(of: day))
            return HoursFormat.english.hoursOfDay(record.actual)
        }
        #expect(hours == ["8", "6.25"])
    }

    @Test
    func `the hours of a day have the digits of the region`() {
        let format = HoursFormat(locale: Locale(identifier: "ar_EG"))
        #expect(format.hoursOfDay(.seconds(8_100)) == "٢٫٢٥")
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
        try days.map { try HoursFormat.english.hoursOfDay(scenario.record(of: $0).actual) }
    }

    private func time(on day: Day, _ start: Int, _ end: Int) -> DateInterval {
        let midnight = scenario.clock.start(of: day)
        return DateInterval(
            start: midnight.addingTimeInterval(Double(start) * 3_600),
            end: midnight.addingTimeInterval(Double(end) * 3_600),
        )
    }
}
