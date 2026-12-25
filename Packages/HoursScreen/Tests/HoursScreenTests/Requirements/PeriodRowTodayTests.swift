import HoursCore
import Testing

@testable import HoursScreen

/// The mark of the target hours up to today on the line of a month and a year.
struct PeriodRowTodayTests {
    private var scenario = Scenario()

    init() throws {
        scenario.today = Day(10, 2, 2_027)
        try scenario.setTarget(40, from: Month(1, of: 2_027))
    }

    /// Returns what stands at the mark of a row, and the target hours of the row.
    private func words(_ row: PeriodRow) -> [String?] {
        [row.upToToday?.text, row.hours.target.content]
    }

    /// Returns whether the mark of a row stands a part of the way to the end of the target hours.
    private func marks(_ row: PeriodRow, _ part: Double) -> Bool {
        guard let end = row.line?.target, let place = row.upToToday?.place else { return false }
        return abs(place / end - part) < 1e-9
    }

    @Test
    func `[SR-f2759121d101/AK-x5qc] the current month has a mark`() {
        let month = scenario.row(.month, beside: .hours(.month))
        #expect(words(month) == ["Target today 64", "160"] && marks(month, 0.4))
    }

    @Test
    func `[SR-f2759121d101/AK-vpv0] the current year has a mark`() {
        let year = scenario.row(.year, beside: .hours(.year))
        #expect(words(year) == ["Target today 232", "2,088"] && marks(year, 232.0 / 2_088))
    }

    @Test
    mutating func `[SR-f2759121d101/AK-z9vv] a day off lowers the mark`() {
        let dayOff = Day(3, 2, 2_027)
        scenario.addAllDay("Hiking", on: dayOff...dayOff)
        let month = scenario.row(.month, beside: .hours(.month))
        #expect(words(month) == ["Target today 56", "152"] && marks(month, 56.0 / 152))
    }

    @Test(arguments: [Day(1, 1, 2_027), Day(1, 3, 2_027)])
    func `[SR-f2759121d101/AK-crft] a month without today has no mark`(day: Day) {
        let month = scenario.row(.month, of: day, beside: .hours(.month))
        #expect(month.upToToday == nil && month.line?.target != nil)
        #expect(!month.hours.spoken.contains("today"))
    }

    @Test
    mutating func `[SR-f2759121d101/AK-gcmf] at midnight the mark moves without a new reading`() {
        let reading = scenario.reading
        scenario.today = Day(11, 2, 2_027)
        let (open, facts) = (
            scenario.state(.hours(.month)),
            Facts(reading, by: scenario.settings, at: scenario.moment),
        )
        let month = PeriodRow(
            of: Period(.month, containing: scenario.today),
            open,
            facts,
            .british,
        )
        #expect(words(month) == ["Target today 72", "160"] && marks(month, 0.45))
    }

    @Test
    mutating func `[SR-f2759121d101/AK-wdqs] without a target there is no mark`() {
        scenario.settings = Scenario().settings
        #expect(words(scenario.row(.month, beside: .hours(.month))) == [nil, nil])
    }

    @Test
    mutating func `[SR-f2759121d101/AK-jmpg] a month that is off as a whole has no mark`() {
        scenario.addAllDay("Hiking", on: scenario.today.month.days)
        #expect(words(scenario.row(.month, beside: .hours(.month))) == [nil, nil])
    }

    @Test
    mutating func `[SR-f2759121d101/AK-cyxy] the mark can stand at the start`() {
        scenario.today = Day(1, 5, 2_027)
        let month = scenario.row(.month, beside: .hours(.month))
        #expect(words(month) == ["Target today 0", "168"] && marks(month, 0))
    }

    @Test
    mutating func `[SR-9cdeeff5da11/AK-vxyv] the hours of the mark are rounded`() throws {
        scenario.today = Day(1, 2, 2_027)
        try scenario.setTarget(38, 24, from: Month(1, of: 2_027))
        let month = scenario.row(.month, beside: .hours(.month))
        #expect(words(month) == ["Target today 7.7", "153.6"] && marks(month, 0.05))
        #expect(month.hours.spoken.hasSuffix(", target up to today 7.7 hours"))
    }
}
