import HoursCore
import Testing

@testable import HoursScreen

/// What the weeks and months on the strip tell of beside what is open.
struct PeriodPartKindTests {
    private var scenario = Scenario()
    private let training = CalendarID("Training")

    init() {
        scenario.addOrdinaryDays(Day(1, 9, 2_026)...Day(9, 10, 2_026))
        scenario.addAllDay("Hiking", on: Day(5, 10, 2_026)...Day(6, 10, 2_026))
        scenario.addOther("Training", 18..<20, on: Day(30, 9, 2_026))
        scenario.addOther("Training", 18..<21, on: Day(1, 10, 2_026))
    }

    /// Returns the figures of the parts beside what is open around today.
    private func figures(_ open: Place.Open) -> [String?] {
        scenario.parts(of: open).map(\.value.text)
    }

    @Test
    func `[SR-9fc8474ed592/AK-vwhn] [SR-9fc8474ed592/AK-ktk3] a year has the rates of its months`()
    {
        let months = scenario.parts(of: .attendance(.year))
        #expect(
            months.map(\.value.text) == Array(repeating: "–", count: 8) + ["64", "71", "–", "–"]
        )
        #expect(months[8].spoken == "September: 64 percent on site")
        #expect(months[11].spoken == "December: no days yet")
        #expect(months[7].spoken == "August: no recorded days")
        #expect(months[8].step == .visit(week: Weeks.number(of: Day(3, 9, 2_026))))
    }

    @Test
    func `[SR-b220165ba282/AK-vtt4] [SR-b220165ba282/AK-sq4s] an open calendar has its own hours`()
    {
        let weeks = scenario.parts(of: .other(training, .month))
        #expect(weeks.map(\.value.text) == ["3", "–", "–", "–", "–"])
        #expect(weeks[0].spoken == "Week 40, 1 to 4 October: 3 hours")
        #expect(weeks[1].spoken == "Week 41, 5 to 11 October: no hours")
        #expect(
            figures(.other(training, .year)) == Array(repeating: "–", count: 8)
                + ["2", "3", "–", "–"]
        )
    }

    @Test
    func `below the settings and beside the other calendars the hours of the work stay`() {
        #expect(figures(.settings(nil)) == figures(.hours(.year)))
        #expect(figures(.others(.month)) == figures(.hours(.month)))
        #expect(figures(.hours(.month)).first == "13.5")
    }

    @Test
    func `a week and the days of a month have no parts`() {
        let opened: [Place.Open?] = [
            nil, .hours(.week), .others(.week), .remaining, .attendance(.week), .attendance(.month),
        ]
        #expect(opened.allSatisfy { scenario.strip(beside: $0) == nil })
    }

    @Test(arguments: [Scenario.vacation, Scenario.commute])
    mutating func `a missing calendar withholds only the rates of the months`(
        calendar: String
    ) throws {
        scenario.removeCalendar(calendar)
        let cause = try #require(scenario.facts.cause)
        #expect(scenario.strip(beside: .attendance(.year)) == .withheld(cause))
        #expect(scenario.parts(of: .other(training, .year)).count == 12)
    }
}
