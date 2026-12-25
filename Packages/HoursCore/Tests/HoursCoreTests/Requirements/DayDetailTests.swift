import Foundation
import HoursCore
import Testing

@Suite("Open a number down to the hours and events of a day")
struct DayDetailTests {
    private var scenario = Scenario()

    init() {
        scenario.assign(.commute, to: Scenario.commute)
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
    mutating func `[SR-1c33d6fc41d7/AK-bxrw] quarter hours are exact`() throws {
        scenario.add("Project", on: .monday, at(9)..<at(15, 15))
        #expect(try hours(on: .monday) == ["6.25"])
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
    mutating func `[SR-1135282adb2a/AK-n4k6] [SR-1135282adb2a/AK-sd05] a later week has its days`()
        throws
    {
        let day = Day(10, in: .february2027)
        scenario.add("Project work", on: day, at(9)..<at(17))
        let week = Period(.week, containing: day).days
        let record = try #require(scenario.evaluation(of: week).record(of: day))
        #expect(week == Day(8, in: .february2027)...Day(14, in: .february2027))
        #expect(HoursFormat.english.hoursOfDay(record.actual) == "8")
        #expect(record.events.map(\.title.text) == ["Project work"])
    }

    @Test
    mutating func `[SR-1135282adb2a/AK-v5wg] [SR-1135282adb2a/AK-ngk6] a week has days of 2 years`()
        throws
    {
        scenario.add("Release", on: .newYear, at(0)..<at(2))
        let week = Period(.week, containing: .newYear).days
        let record = try #require(scenario.evaluation(of: week).record(of: .newYear))
        #expect(week == Day(28, in: .december2026)...Day(3, in: .january2027))
        #expect(HoursFormat.english.hoursOfDay(record.actual) == "2")
        #expect(record.events.map(\.title.text) == ["Release"])
    }

    @Test
    func `the hours of a day have the digits of the region`() {
        let format = HoursFormat(locale: Locale(identifier: "ar_EG"))
        #expect(format.hoursOfDay(.seconds(8_100)) == "٢٫٢٥")
    }

    @Test
    mutating func `[SR-2c058470ca47/AK-k4bw] a day has its events in the order of their times`()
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
    mutating func `[SR-2c058470ca47/AK-hd2j] a commute is among the events and marked`() throws {
        scenario.add("Train", on: .monday, at(7)..<at(8), in: Scenario.commute)
        scenario.add("Project work", on: .monday, at(8)..<at(12))
        #expect(try scenario.record(of: .monday).events.map(\.isCommute) == [true, false])
    }

    @Test
    mutating func `[SR-2c058470ca47/AK-czc7] an event over midnight keeps its times`() throws {
        scenario.add("Release", on: .monday, at(22)..<at(26))
        let events = try scenario.record(of: .tuesday).events
        #expect(events.map(\.time) == [time(on: .monday, 22, 26)])
    }

    @Test
    func `[SR-2c058470ca47/AK-fx1f] an ordinary day without an event has nothing`() throws {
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
