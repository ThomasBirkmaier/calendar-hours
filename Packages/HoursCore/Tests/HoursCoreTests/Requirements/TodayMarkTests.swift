import HoursCore
import Testing

@Suite("Mark the target hours up to today")
struct TodayMarkTests {
    private static let today = Day(10, in: .february2027)

    private var scenario = Scenario()

    init() throws {
        try scenario.setTarget(40, from: .january2027)
    }

    @Test
    func `[SR-f2759121d101/AK-x5qc] [SR-f2759121d101/AK-gcmf] the mark moves with the day`() {
        #expect(mark(in: .month, on: Self.today) == .hours(64))
        #expect(mark(in: .month, on: Self.today.advanced(by: 1)) == .hours(72))
    }

    @Test
    func `[SR-f2759121d101/AK-vpv0] a year has its mark`() {
        #expect(mark(in: .year, on: Self.today) == .hours(232))
    }

    @Test
    mutating func `[SR-f2759121d101/AK-z9vv] a day off lowers the mark`() {
        scenario.addAllDay(
            "Away",
            on: .init(3, in: .february2027) ... .init(3, in: .february2027),
        )
        #expect(mark(in: .month, on: Self.today) == .hours(56))
    }

    @Test
    mutating func `[SR-f2759121d101/AK-cyxy] before the first target hours the mark is at 0`()
        throws
    {
        #expect(mark(in: .month, on: Month.may2027.first) == .zero)
        #expect(mark(in: .month, on: Month.may2027.first.advanced(by: 2)) == .hours(8))
        try scenario.setTarget(0, from: .january2027)
        try scenario.setTarget(40, from: .march2027)
        #expect(mark(in: .year, on: Self.today) == .zero)
    }

    @Test(arguments: [Month.january2027, .march2027])
    func `[SR-f2759121d101/AK-crft] a month without today has no mark`(month: Month) {
        #expect(mark(in: .month, of: month.first, on: Self.today) == nil)
    }

    @Test
    mutating func `[SR-f2759121d101/AK-wdqs] without a target there is no mark`() {
        scenario = Scenario()
        #expect(mark(in: .month, on: Self.today) == nil)
    }

    private func mark(in unit: Period.Unit, on today: Day) -> Duration? {
        mark(in: unit, of: today, on: today)
    }

    private func mark(in unit: Period.Unit, of day: Day, on today: Day) -> Duration? {
        let period = Period(unit, containing: day)
        return scenario.evaluation(of: period.days).target(of: period, upTo: today)
    }
}
