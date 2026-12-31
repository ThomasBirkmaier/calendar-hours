import HoursCore
import Testing

@testable import HoursScreen

/// The widget of seven weeks after a tap on one of its columns.
struct SevenWeeksChoiceTests {
    private var scenario = Scenario()
    private let thisMonday = Day(11, 1, 2_027)
    private let lastMonday = Day(4, 1, 2_027)

    init() throws {
        scenario.today = Day(13, 1, 2_027)
        try scenario.setTarget(36)
        scenario.addOrdinaryDays(thisMonday...thisMonday.advanced(by: 6))
        scenario.addWeek(from: lastMonday, [at(8), at(8), at(8), at(8), at(6, 30)])
    }

    /// Returns the widget once somebody has tapped columns of it.
    private func widget(
        tapping taps: KeyValuePairs<String, Int>,
        seen: Int? = nil,
    ) throws -> WidgetPage {
        try scenario.widget(tapping: taps, in: .sevenWeeks, seen: seen)
    }

    @Test
    func `[SR-b502d393fd6f/AK-qwwg] the tapped week stands in the place of the current one`()
        throws
    {
        let widget = try widget(tapping: ["W1": at(10)])
        let glass = try #require(widget.glass)
        #expect(glass.name.title == "Week 1" && glass.subtitle == "4 – 10 Jan")
        #expect(glass.hours.text == "38.5" && glass.hours.behindActual == "/ 36")
        #expect(glass.onSite?.rate.percent == .known("0%"))
        #expect(widget.days.map(\.id) == Array(lastMonday...lastMonday.advanced(by: 4)))
        #expect(widget.days.allSatisfy { !$0.isToday && $0.isAtHome })
        #expect(widget.spoken.hasPrefix("Week 1, 4 to 10 January: actual 38.5 hours"))
        #expect(widget.spoken.contains("Monday 8 hours, "))
    }

    @Test
    func `[SR-b502d393fd6f/AK-ps7x] the columns keep their places`() throws {
        let atRest = try scenario.widget(.sevenWeeks).weeks
        let chosen = try widget(tapping: ["W1": at(10)]).weeks
        #expect(chosen.map(\.id) == atRest.map(\.id) && chosen.map(\.label) == atRest.map(\.label))
        #expect(chosen.map(\.line) == atRest.map(\.line))
        #expect(chosen.filter(\.isRead).map(\.label) == ["W1"])
        #expect(chosen.map(\.place) == (0...6).map { .column($0, isRead: $0 == 5) })
    }

    @Test
    func `[SR-b502d393fd6f/AK-zc7c] a tap on “Now” leads back`() throws {
        let widget = try widget(tapping: ["W1": at(10), "Now": at(10, 1)])
        #expect(try widget == scenario.widget(.sevenWeeks))
    }

    @Test
    func `[SR-b502d393fd6f/AK-nfdp] [SR-b502d393fd6f/AK-ss34] it stays for five minutes`() throws {
        let subtitles = try [at(10, 4), at(10, 5)]
            .map { try widget(tapping: ["W1": at(10)], seen: $0).glass?.subtitle }
        #expect(subtitles == ["4 – 10 Jan", "11 – 17 Jan"])
    }

    @Test
    func `[SR-b502d393fd6f/AK-mxmb] a week without a column is not read`() throws {
        let (time, later) = (
            scenario.time(on: scenario.today, at(10)),
            scenario.time(on: scenario.today, at(10, 1)),
        )
        // The first one has the first column, and the second one has none.
        let subtitles = try [Day(30, 11, 2_026), Day(23, 11, 2_026)]
            .map { monday in
                let choice = WeekChoice(Period(.week, containing: monday), at: time)
                return try scenario.widget(.sevenWeeks, read: later, choice: choice)
                    .glass?
                    .subtitle
            }
        #expect(subtitles == ["30 Nov – 6 Dec", "11 – 17 Jan"])
    }

    @Test
    mutating func `[SR-b502d393fd6f/AK-sp1q] month and year stay the current ones`() throws {
        scenario.addWork(from: Day(14, 12, 2_026), 20)
        let widget = try widget(tapping: ["W51": at(10)])
        #expect(widget.glass?.hours.text == "20")
        #expect(widget.rows.map(\.name.title) == ["January", "2027"])
        #expect(try widget.rows == scenario.widget(.sevenWeeks).rows)
    }

    @Test
    func `the first column leaves with its week, and then the new one is read`() throws {
        let first = Period(.week, containing: Day(30, 11, 2_026))
        var scenario = scenario
        scenario.today = Day(17, 1, 2_027)
        let choice = WeekChoice(first, at: scenario.time(on: scenario.today, at(23, 58)))
        let subtitles = try [at(23, 59), at(24)]
            .map { minutes in
                try scenario
                    .widget(
                        .sevenWeeks,
                        read: choice.time,
                        seen: scenario.time(on: scenario.today, minutes),
                        choice: choice,
                    )
                    .glass?
                    .subtitle
            }
        #expect(subtitles == ["30 Nov – 6 Dec", "18 – 24 Jan"])
    }
}
