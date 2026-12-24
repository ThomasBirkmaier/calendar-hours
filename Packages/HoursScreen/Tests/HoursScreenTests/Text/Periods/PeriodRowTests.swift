import HoursCore
import Testing

@testable import HoursScreen

struct PeriodRowTests {
    private var scenario = Scenario()

    init() throws {
        try scenario.setTarget(36)
        scenario.setGoal(60)
        scenario.addOrdinaryDays(Day(1, 10, 2_026)...Day(18, 10, 2_026))
    }

    @Test
    func `the month of today has all its figures and marks`() {
        let month = scenario.row(.month)
        #expect(month.name.title == "October" && month.name.dates == nil)
        #expect(month.hours.behindActual == "/ 158.4")
        #expect(month.line?.target != nil && month.upToToday != nil)
        #expect(month.goal == 0.6 && month.remaining != nil)
        #expect(month.hours.step == .tap(.hours(.month)))
    }

    @Test(arguments: [Day(14, 10, 2_026), Day(14, 1, 2_026)])
    mutating func `a year has no goal, also while its first month still needs days`(today: Day) {
        scenario.today = today
        let year = scenario.row(.year)
        #expect(year.name.title == "2026" && year.hours.step == .tap(.hours(.year)))
        #expect(year.upToToday != nil && year.goal == nil && year.remaining == nil)
        #expect(scenario.row(.month).remaining != nil)
    }

    @Test(arguments: [Period.Unit.month, .year])
    func `before the first reading a row has only its name and an empty line`(unit: Period.Unit) {
        let period = Period(unit, containing: scenario.today)
        let row = PeriodRow(of: period, .nothing, Facts(nil, at: scenario.moment), .british)
        #expect(row.hours.actual == .waiting && row.hours.target == .waiting)
        #expect(row.rate.percent == .waiting && row.line == HoursLine(filled: 0, target: nil))
        #expect(row.upToToday == nil && row.goal == nil && row.remaining == nil)
        #expect(row.hours.spoken == row.name.title && row.rate.spoken == row.name.title)
    }
}
