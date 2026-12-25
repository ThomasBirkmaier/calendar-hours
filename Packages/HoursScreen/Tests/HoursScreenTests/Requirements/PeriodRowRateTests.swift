import HoursCore
import Testing

@testable import HoursScreen

/// The attendance rate that the home screen shows for a month and a year.
struct PeriodRowRateTests {
    private var scenario = Scenario()

    @Test
    mutating func `[SR-34259204ccc7/AK-d59c] five of twenty days of a month`() {
        scenario.record(Month(2, of: 2_027), onSite: 5, atHome: 15)
        let rate = scenario.row(.month).onSite?.rate
        #expect(rate?.percent == .known("25\u{202F}%") && rate?.part == 0.25)
        #expect(rate?.step == .tap(.attendance(.month)))
    }

    @Test
    mutating func `[SR-34259204ccc7/AK-hjny] half of the days of a year`() {
        let days = Period(.year, containing: scenario.today).days.filter(\.weekday.isWorkingDay)
        for day in days.prefix(110) { scenario.addCommute(on: day) }
        scenario.addWork(lasting: at(8), on: days.prefix(220))
        let rate = scenario.row(.year).onSite?.rate
        #expect(rate?.percent == .known("50\u{202F}%") && rate?.part == 0.5)
        #expect(rate?.step == .tap(.attendance(.year)))
    }

    @Test(arguments: zip([(1, 7), (14, 7)], ["13", "67"]))
    mutating func `[SR-3e2691f96f24/AK-zmh6] [SR-3e2691f96f24/AK-pzfn] a rate is rounded`(
        days: (onSite: Int, atHome: Int),
        percent: String,
    ) {
        scenario.record(Month(1, of: 2_027), onSite: days.onSite, atHome: days.atHome)
        #expect(scenario.row(.month).onSite?.rate.percent == .known("\(percent)\u{202F}%"))
    }
}
