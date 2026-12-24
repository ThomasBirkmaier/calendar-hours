import HoursCore
import Testing

@testable import HoursScreen

/// What the home screen shows for a week whose figures the calendars leave open.
struct WeekCauseTests {
    private var scenario = Scenario()

    /// What stands instead of figures.
    private var title: String? {
        if case .cause(let text) = scenario.week().note { text.title } else { nil }
    }

    init() throws {
        try scenario.setTarget(40)
        scenario.addOrdinaryDays(Period(.week, containing: scenario.today).days)
    }

    /// Checks that a cause withholds everything but the actual hours.
    private func onlyActualHoursStay(withheldBy cause: Cause) {
        let week = scenario.week(beside: .hours(.week))
        #expect(week.hours.target == .withheld(cause) && week.difference == .withheld(cause))
        #expect(scenario.week().difference == .nothing)
        #expect(week.onSite?.rate.percent == .withheld(cause))
        #expect(week.onSite?.title == nil && week.onSite?.rate.part == 0)
    }

    /// Checks that a cause withholds every figure.
    private func noFigureStays(withheldBy cause: Cause) {
        onlyActualHoursStay(withheldBy: cause)
        let hours = scenario.week().hours
        #expect(hours.actual == .withheld(cause) && hours.behindActual == nil)
    }

    @Test
    mutating func `[SR-fa15447615b1/AK-zn17] a denied access`() {
        scenario.access = .denied
        #expect(title == "No calendar access")
        noFigureStays(withheldBy: .accessDenied)
    }

    @Test
    mutating func `[SR-fa15447615b1/AK-qq40] an undecided access`() {
        scenario.access = .undecided
        #expect(title == "No calendar access")
        noFigureStays(withheldBy: .accessUndecided)
    }

    @Test
    mutating func `[SR-fa15447615b1/AK-cv9y] no work calendar`() {
        scenario.assign(nil, to: Scenario.work)
        #expect(title == "Which calendar holds your work?")
        noFigureStays(withheldBy: .noWorkCalendar)
    }

    @Test
    mutating func `[SR-fa15447615b1/AK-pks4] a missing work calendar`() throws {
        scenario.removeCalendar(Scenario.work)
        #expect(title == "Calendar missing: Office")
        noFigureStays(withheldBy: try #require(scenario.reading.cause))
        let spoken = "This week, 12 to 18 October: Calendar missing: Office"
        #expect(
            scenario.week().hours.spoken == spoken && scenario.week().onSite?.rate.spoken == spoken
        )
    }

    @Test(arguments: [Scenario.vacation, Scenario.holidays])
    mutating func `[SR-fa15447615b1/AK-js56] [SR-fa15447615b1/AK-ztwm] only hours stay`(
        calendar: String
    ) throws {
        scenario.removeCalendar(calendar)
        #expect(title == "Calendar missing: \(calendar)")
        onlyActualHoursStay(withheldBy: try #require(scenario.reading.cause))
        #expect(scenario.week().hours.actual == .known("37.5"))
        #expect(scenario.week().hours.behindActual == "h")
    }

    @Test
    mutating func `with two missing calendars the hours name only the one that they need`() {
        scenario.removeCalendar(Scenario.work)
        scenario.removeCalendar(Scenario.vacation)
        #expect(title == "Calendars missing: Office and Vacation")
        #expect(scenario.week().hours.spoken.hasSuffix("October: Calendar missing: Office"))
    }

    @Test
    mutating func `[SR-fa15447615b1/AK-s395] roles that no calendar has are no cause`() {
        scenario.assign(nil, to: Scenario.vacation)
        scenario.assign(nil, to: Scenario.holidays)
        #expect(scenario.week().hours.target == .known("40") && scenario.week().note == nil)
    }
}
