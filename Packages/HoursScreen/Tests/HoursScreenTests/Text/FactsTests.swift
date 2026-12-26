import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct FactsTests {
    private var scenario = Scenario()

    private var week: Period { Period(.week, containing: scenario.today) }

    /// The states of all that the facts give, with a reading that was made before.
    private func areWaiting(_ facts: Facts) -> Bool {
        facts.summary(of: week) == .waiting && facts.records(of: week.days) == .waiting
            && facts.cause == nil
    }

    @Test
    func `figures wait for the first reading`() {
        #expect(areWaiting(scenario.unread))
    }

    @Test
    mutating func `figures of another time zone make room for the next reading`() throws {
        let reading = scenario.reading
        #expect(!areWaiting(Facts(reading, by: scenario.settings, at: scenario.moment)))
        let offset = scenario.clock.timeZone.secondsFromGMT() == 0 ? 3_600 : 0
        scenario.clock = DayClock(timeZone: try #require(TimeZone(secondsFromGMT: offset)))
        #expect(areWaiting(Facts(reading, by: scenario.settings, at: scenario.moment)))
    }

    @Test
    mutating func `the use of the calendars is known with the figures and never without them`() {
        let (reading, use) = (scenario.reading, scenario.use)
        #expect(scenario.facts.use == .known(use))
        let facts = { (scenario: Scenario, reading: Reading?, use: CalendarUse?) in
            Facts(reading, by: scenario.settings, at: scenario.moment, use: use)
        }
        #expect(facts(scenario, nil, use).use == .waiting)
        // A widget does not ask for it.
        #expect(facts(scenario, reading, nil).use == .waiting)
        scenario.access = .denied
        #expect(facts(scenario, reading, use).use == .withheld(.accessDenied))
    }

    @Test
    mutating func `figures go as soon as the access ends`() {
        let reading = scenario.reading
        scenario.access = .denied
        let facts = Facts(reading, by: scenario.settings, at: scenario.moment)
        #expect(facts.access == .denied && facts.cause == .accessDenied)
        #expect(facts.summary(of: week) == .withheld(.accessDenied))
        #expect(facts.records(of: week.days) == .withheld(.accessDenied))
    }

    @Test
    mutating func `a cause of an access that has come does not stay`() {
        scenario.access = .undecided
        let reading = scenario.reading
        scenario.access = .granted
        #expect(areWaiting(Facts(reading, by: scenario.settings, at: scenario.moment)))
    }

    @Test
    mutating func `days on site follow the settings only until the first reading`() {
        scenario.setGoal(60)
        let used = DaysOnSite(goal: OnSiteGoal(percent: 60))
        let reading = scenario.reading
        #expect(scenario.unread.daysOnSite == used)
        scenario.assign(nil, to: Scenario.commute)
        #expect(scenario.unread.daysOnSite == nil)
        // The figures are still those of the reading, so all of it goes with the next one.
        let facts = { (scenario: Scenario) in
            Facts(reading, by: scenario.settings, at: scenario.moment)
        }
        #expect(facts(scenario).daysOnSite == used && scenario.facts.daysOnSite == nil)
        scenario.access = .denied
        #expect(facts(scenario).daysOnSite == used)
    }

    @Test
    mutating func `without all work calendars the days are unknown`() throws {
        scenario.calendars.append("Shifts")
        scenario.assign(.work, to: "Shifts")
        #expect(scenario.facts.records(of: week.days).content != nil)
        scenario.removeCalendar("Shifts")
        let cause = try #require(scenario.facts.cause)
        #expect(scenario.facts.records(of: week.days) == .withheld(cause))
    }

    @Test(arguments: [nil, Scenario.vacation, Scenario.work])
    mutating func `a period that has not been read is on its way`(missing: String?) {
        #expect(scenario.facts.records(of: week.days).content?.count == 7)
        if let missing { scenario.removeCalendar(missing) }
        let later = week.advanced(by: 500)
        #expect(scenario.facts.summary(of: later) == .waiting)
        #expect(scenario.facts.records(of: later.days) == .waiting)
        #expect(scenario.facts.records(of: later.days, for: .attendance) == .waiting)
    }

    @Test
    func `the events of an other calendar on a day are on their way until it is read`() {
        let later = week.advanced(by: 500).days.lowerBound
        #expect(scenario.facts.events(of: CalendarID("Training"), on: later) == .waiting)
        #expect(
            scenario.facts.events(of: CalendarID("Training"), on: scenario.today) == .known([])
        )
    }

    @Test
    mutating func `two missing calendars withhold each day with both or with that of the work`()
        throws
    {
        scenario.removeCalendar(Scenario.work)
        scenario.removeCalendar(Scenario.vacation)
        let cause = try #require(scenario.facts.cause)
        #expect(scenario.facts.records(of: week.days, for: .attendance) == .withheld(cause))
        let work = try #require(cause.of(.actualHours))
        #expect(scenario.facts.records(of: week.days) == .withheld(work) && work != cause)
    }
}
