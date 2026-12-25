import HoursCore
import Testing

@testable import HoursScreen

/// What VoiceOver speaks about the figures of a month and a year.
struct PeriodRowVoiceTests {
    private var scenario = Scenario()

    @Test
    mutating func `[SR-c7b9b036cd57/AK-hm93] the rate with the day that is still needed`() {
        scenario.setGoal(60)
        scenario.record(Month(10, of: 2_026), onSite: 13, atHome: 9)
        let month = scenario.row(.month)
        #expect(
            month.onSite?.rate.spoken == "October: 59 percent on site, 1 more day on site needed"
        )
        #expect(month.onSite?.remaining?.spoken == "October: 1 more day on site needed")
        #expect(scenario.row(.year).onSite?.rate.spoken == "2026: 59 percent on site")
    }

    @Test
    mutating func `[SR-c7b9b036cd57/AK-m53b] the target hours up to today`() throws {
        try scenario.setTarget(36)
        #expect(
            scenario.row(.month).hours.spoken
                == "October: actual 0 hours, target 158.4 hours, target up to today 72 hours"
        )
    }

    @Test
    mutating func `several days that are needed are spoken as such`() {
        scenario.setGoal(60)
        let month = scenario.row(.month, of: Day(1, 11, 2_026))
        #expect(month.onSite?.rate.spoken == "November: no days yet, 13 more days on site needed")
    }
}
