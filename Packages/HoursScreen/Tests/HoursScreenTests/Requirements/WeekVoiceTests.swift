import HoursCore
import Testing

@testable import HoursScreen

/// What VoiceOver speaks about the figures of a week.
struct WeekVoiceTests {
    private var scenario = Scenario()
    private let monday = Day(11, 1, 2_027)

    private var week: WeekPage { scenario.week(of: monday, beside: .hours(.week)) }

    init() throws {
        scenario.today = Day(20, 1, 2_027)
        try scenario.setTarget(36, from: Month(1, of: 2_027))
    }

    @Test
    mutating func `[SR-c7b9b036cd57/AK-w23n] the actual hours and the target hours`() {
        scenario.addOrdinaryDays(monday...monday.advanced(by: 4))
        #expect(
            scenario.week(of: monday).hours.spoken
                == "Week 2, 11 to 17 January: actual 37.5 hours, target 36 hours"
        )
        #expect(week.onSite?.rate.spoken == "Week 2, 11 to 17 January: 60 percent on site")
    }

    @Test
    mutating func `[SR-c7b9b036cd57/AK-vq6x] hours over the target`() {
        scenario.addOrdinaryDays(monday...monday.advanced(by: 4))
        #expect(
            week.difference.content?.spoken
                == "Week 2, 11 to 17 January: 1.5 hours over the target"
        )
    }

    @Test
    mutating func `[SR-c7b9b036cd57/AK-t49m] hours under the target`() {
        scenario.add("Project", on: monday, 0..<at(17))
        scenario.add("Project", on: monday.advanced(by: 1), 0..<at(17))
        #expect(
            week.difference.content?.spoken == "Week 2, 11 to 17 January: 2 hours under the target"
        )
    }

    @Test
    mutating func `as many hours as the target are no zero`() {
        scenario.add("Project", on: monday, 0..<at(18))
        scenario.add("Project", on: monday.advanced(by: 1), 0..<at(18))
        #expect(
            week.difference.content?.spoken
                == "Week 2, 11 to 17 January: as many hours as the target"
        )
    }
}
