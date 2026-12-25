import HoursCore
import Testing

@testable import HoursScreen

/// What the home screen shows when the calendars leave its figures open.
struct HomePageCauseTests {
    private static let units = [Period.Unit.month, .year]

    private var scenario = Scenario()

    init() throws {
        try scenario.setTarget(40)
        scenario.setGoal(60)
        scenario.addOrdinaryDays(Period(.week, containing: scenario.today).days)
        scenario.addOther("Training", 18..<20, on: scenario.today)
    }

    /// Checks that a cause withholds everything but the actual hours of a row.
    private func onlyActualHoursStay(in row: PeriodRow, withheldBy cause: Cause) {
        #expect(row.hours.target == .withheld(cause))
        #expect(row.onSite?.rate.percent == .withheld(cause))
        #expect(row.line == nil && row.upToToday == nil)
        #expect(row.onSite?.goal == nil && row.onSite?.remaining == nil)
    }

    @Test(
        arguments: [CalendarAccess.denied, .undecided],
        [Step.today, .tap(.hours(.year)), .tap(.settings(nil))],
    )
    mutating func `[SR-fa15447615b1/AK-zn17] [SR-fa15447615b1/AK-qq40] without access no figure`(
        access: CalendarAccess,
        step: Step,
    ) throws {
        #expect(scenario.home(after: [step]).figures != nil)
        scenario.access = access
        let cause = CauseText(try #require(scenario.moment.missingAccess))
        #expect(cause.title == "No calendar access")
        #expect(scenario.home(after: [step]).noAccess?.cause == cause)
        #expect(scenario.home(after: [step]).noAccess.map { $0.notice == nil } == true)
        scenario.memory.isStored = false
        #expect(scenario.home(after: [step]).noAccess?.notice == .notStored)
    }

    @Test
    mutating func `[SR-fa15447615b1/AK-x3mt] a missing work calendar`() throws {
        scenario.removeCalendar(Scenario.work)
        let page = try #require(scenario.home(after: []).figures)
        let cause = try #require(scenario.facts.cause)
        #expect(CauseText(cause).title == "Calendar missing: Office")
        #expect(page.week.note == .cause(CauseText(cause)))
        for row in [page.month, page.year] {
            onlyActualHoursStay(in: row, withheldBy: cause)
            #expect(row.hours.actual == .withheld(cause) && row.hours.behindActual == nil)
            #expect(row.hours.spoken == "\(row.name.title): Calendar missing: Office")
            #expect(row.onSite?.rate.spoken == "\(row.name.title): Calendar missing: Office")
        }
    }

    @Test(arguments: units)
    mutating func `a missing vacation calendar leaves the actual hours`(unit: Period.Unit) throws {
        scenario.removeCalendar(Scenario.vacation)
        let row = scenario.row(unit)
        onlyActualHoursStay(in: row, withheldBy: try #require(scenario.facts.cause))
        #expect(row.hours.actual == .known("37.5") && row.hours.behindActual == "h")
        #expect(row.hours.spoken == "\(row.name.title): actual 37.5 hours")
    }

    @Test
    mutating func `without a work calendar only the week says so`() {
        scenario.assign(nil, to: Scenario.work)
        let page = scenario.home(after: []).figures
        #expect(page?.week.note == .cause(CauseText(.noWorkCalendar)))
        #expect(page?.month.hours.actual == .withheld(.noWorkCalendar))
        #expect(page?.year.onSite?.rate.percent == .withheld(.noWorkCalendar))
    }
}
