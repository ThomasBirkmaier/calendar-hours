import HoursCore
import Testing

@testable import HoursScreen

/// The large widget after a tap on a week of its list.
struct WidgetChoiceTests {
    private var scenario = Scenario()
    private let thisMonday = Day(11, 1, 2_027)
    private let lastMonday = Day(4, 1, 2_027)
    private let december = Day(14, 12, 2_026)

    init() throws {
        scenario.today = Day(13, 1, 2_027)
        try scenario.setTarget(36)
        scenario.addOrdinaryDays(thisMonday...thisMonday.advanced(by: 6))
        // 38.5 hours in the week before, and with three hours of commutes on two days 41.5.
        scenario.addWeek(from: lastMonday, [at(8), at(8), at(8), at(8), at(6, 30)])
        for day in [lastMonday, lastMonday.advanced(by: 2)] {
            scenario.add("Train", on: day, at(18)..<at(19, 30), in: Scenario.commute)
        }
    }

    /// The dates of the week on the glass and the labels of those below it.
    private func weeks(_ widget: WidgetPage) -> [String?] {
        [widget.glass?.subtitle] + widget.list.map(\.label)
    }

    @Test
    func `[SR-f39de8e05772/AK-f832] the tapped week stands in the place of the current one`()
        throws
    {
        let glass = try #require(try scenario.widget(tapping: ["4 Jan": at(10)]).glass)
        #expect(glass.name.title == "Week 1" && glass.subtitle == "4 – 10 Jan")
        #expect(glass.hours.actual == .known("38.5") && glass.hours.target == .known("36"))
        #expect(glass.difference == "+2.5")
    }

    @Test
    func `[SR-f39de8e05772/AK-qgj6] with its rate and its time with the commute`() throws {
        let glass = try #require(try scenario.widget(tapping: ["4 Jan": at(10)]).glass)
        #expect(glass.rateTitle == "On site" && glass.onSite?.rate.percent == .known("40%"))
        #expect(glass.hours.withCommute == "41.5 with commute")
    }

    @Test
    func `[SR-f39de8e05772/AK-t9v6] the last row then holds the current week`() throws {
        let list = try scenario.widget(tapping: ["4 Jan": at(10)]).list
        #expect(list.map(\.label) == ["28 Dec", "21 Dec", "14 Dec", "Now"])
        #expect(list.map(\.isNow) == [false, false, false, true])
        #expect(list.last?.hours.text == "37.5" && list.last?.line?.blocks.count == 5)
    }

    @Test
    func `[SR-f39de8e05772/AK-wqy1] a tap on it leads back`() throws {
        let widget = try scenario.widget(tapping: ["4 Jan": at(10), "Now": at(10, 1)])
        #expect(weeks(widget) == ["11 – 17 Jan", "4 Jan", "28 Dec", "21 Dec", "14 Dec"])
        #expect(try scenario.widget(.large) == widget)
    }

    @Test
    func `[SR-f39de8e05772/AK-khnd] from there one goes further back`() throws {
        let widget = try scenario.widget(tapping: ["4 Jan": at(10), "21 Dec": at(10, 1)])
        #expect(weeks(widget) == ["21 – 27 Dec", "14 Dec", "7 Dec", "30 Nov", "Now"])
    }

    @Test
    func `[SR-f39de8e05772/AK-md0k] [SR-f39de8e05772/AK-m3v4] it stays for five minutes`() throws {
        let before = try scenario.widget(tapping: ["4 Jan": at(10)], seen: at(10, 4))
        #expect(weeks(before) == ["4 – 10 Jan", "28 Dec", "21 Dec", "14 Dec", "Now"])
        let after = try scenario.widget(tapping: ["4 Jan": at(10)], seen: at(10, 5))
        #expect(weeks(after) == ["11 – 17 Jan", "4 Jan", "28 Dec", "21 Dec", "14 Dec"])
        #expect(after.glass?.hours.text == "37.5")
    }

    @Test
    func `[SR-f39de8e05772/AK-yhgy] every tap has five minutes of its own`() throws {
        let subtitles = try [at(10, 8), at(10, 9)]
            .map { seen in
                try scenario.widget(tapping: ["4 Jan": at(10), "21 Dec": at(10, 4)], seen: seen)
                    .glass?
                    .subtitle
            }
        #expect(subtitles == ["21 – 27 Dec", "11 – 17 Jan"])
    }

    @Test
    mutating func `[SR-f39de8e05772/AK-qzs6] month and year stay the current ones`() throws {
        scenario.addWork(from: december, 20)
        let widget = try scenario.widget(tapping: ["14 Dec": at(10)])
        #expect(widget.glass?.hours.text == "20")
        #expect(widget.rows.map(\.name.title) == ["January", "2027"])
        #expect(widget.rows.map(\.hours.text) == ["76", "76"])
        #expect(try scenario.widget(.large).rows == widget.rows)
    }

    @Test
    mutating func `at midnight before a Monday the tapped week stays, and “Now” is the new one`()
        throws
    {
        scenario.today = Day(17, 1, 2_027)
        scenario.addWork(from: Day(18, 1, 2_027), 3)
        let taps: KeyValuePairs = ["4 Jan": at(23, 58)]
        let sunday = try scenario.widget(tapping: taps, seen: at(23, 59))
        #expect(weeks(sunday) == ["4 – 10 Jan", "28 Dec", "21 Dec", "14 Dec", "Now"])
        #expect(sunday.list.last?.hours.text == "37.5")
        let monday = try scenario.widget(tapping: taps, seen: at(24))
        #expect(weeks(monday) == ["4 – 10 Jan", "28 Dec", "21 Dec", "14 Dec", "Now"])
        #expect(monday.list.last?.hours.text == "3")
        let later = try scenario.widget(tapping: taps, seen: at(24, 3))
        #expect(weeks(later) == ["18 – 24 Jan", "11 Jan", "4 Jan", "28 Dec", "21 Dec"])
    }
}
