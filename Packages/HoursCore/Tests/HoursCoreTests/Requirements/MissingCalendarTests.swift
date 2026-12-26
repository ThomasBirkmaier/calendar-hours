import HoursCore
import Testing

@Suite("Show no number that a missing calendar makes wrong")
struct MissingCalendarTests {
    private var scenario = Scenario()

    private var week: ShownFigures {
        get throws { try scenario.shows(.week, of: .monday) }
    }
    /// Whether somebody still has to say which holidays are off.
    private var needsHolidays: Bool { scenario.rules.needsHolidays(among: scenario.events) }

    init() throws {
        try scenario.setTarget(40, from: .january2027)
        scenario.assign(.commute, to: Scenario.commute)
        scenario.addWork(on: [.monday])
        scenario.add("Bookkeeping", on: .tuesday, at(9)..<at(11), in: Scenario.household)
    }

    @Test
    mutating func `[SR-fa15447615b1/AK-pks4] without the work calendar there is no number`() {
        scenario.calendars = [Scenario.vacation, Scenario.holidays, Scenario.commute]
        #expect(scenario.assignment.hasChosenWork)
        #expect(scenario.assignment.missing.map(\.key.title) == ["work"])
        hasNoNumber(in: .week)
    }

    @Test
    mutating func `[SR-fa15447615b1/AK-cv9y] without a chosen work calendar there is no number`() {
        scenario.assign(nil, to: Scenario.work)
        #expect(!scenario.assignment.hasChosenWork)
        hasNoNumber(in: .week)
    }

    @Test
    mutating func `[SR-fa15447615b1/AK-x3mt] a month without the work calendar has no number`()
        throws
    {
        scenario.calendars = [Scenario.vacation, Scenario.holidays, Scenario.commute]
        hasNoNumber(in: .month)
        let month = Month.january2027
        let evaluation = scenario.evaluation(of: month.days)
        #expect(evaluation.target(of: Period(.month, containing: .monday), upTo: .monday) == nil)
        let goal = OnSiteGoal(percent: 60)
        let remaining = evaluation.remainingDays(
            in: month,
            goal: try #require(goal),
            today: .monday,
        )
        #expect(remaining == nil)
    }

    @Test
    mutating func `[SR-fa15447615b1/AK-jcp6] other calendars keep their hours`() throws {
        scenario.removeCalendar(Scenario.work)
        #expect(try week.otherCalendars == [Scenario.household: "2"])
    }

    @Test(arguments: [Scenario.vacation, Scenario.holidays])
    mutating func `[SR-fa15447615b1/AK-js56] [SR-fa15447615b1/AK-ztwm] only hours stay`(
        missing: CalendarID
    ) throws {
        scenario.removeCalendar(missing)
        #expect(scenario.assignment.missing.map(\.key.title) == [missing.rawValue])
        let january = Month.january2027
        let goal = OnSiteGoal(percent: 60)
        let remaining = scenario.evaluation(of: january.days)
            .remainingDays(in: january, goal: try #require(goal), today: .monday)
        #expect(remaining == nil)
        #expect(try week.actual == "8")
        #expect(try week.target == nil)
        #expect(try week.difference == nil)
        #expect(try week.attendance == nil)
    }

    @Test
    mutating func `[SR-fa15447615b1/AK-cszh] without a commute calendar only the rate goes`()
        throws
    {
        scenario.addCalendar(Scenario.secondCommute, as: .commute)
        scenario.addWork(on: [.tuesday])
        scenario.addCommute(on: [.tuesday])
        scenario.removeCalendar(Scenario.secondCommute)
        #expect(scenario.assignment.missing.map(\.key.title) == ["commute 2"])
        #expect(try week.actual == "16")
        #expect(try week.target == "40")
        #expect(try week.attendance == nil)
        #expect(try scenario.record(of: .tuesday).attendance == .onSite)
        #expect(try scenario.record(of: .monday).attendance == nil)
        #expect(try scenario.record(of: .monday).target == .hours(8))
    }

    @Test(arguments: [Scenario.vacation, Scenario.holidays])
    mutating func `a day with a commute stays certain, but no rate comes of it`(
        missing: CalendarID
    ) throws {
        scenario.addWork(on: [.tuesday, .saturday])
        scenario.addCommute(on: [.tuesday, .saturday])
        #expect(try scenario.record(of: .monday).attendance == .atHome)
        scenario.removeCalendar(missing)
        #expect(try scenario.record(of: .tuesday).attendance == .onSite)
        // Each of the others could be a day off or has nothing to do with days on site.
        #expect(try scenario.record(of: .monday).attendance == nil)
        #expect(try scenario.record(of: .saturday).attendance == nil)
        #expect(try week.attendance == nil)
    }

    @Test
    mutating func `[SR-fa15447615b1/AK-s395] calendars that nobody chose are not missing`() throws {
        scenario.assign(nil, to: Scenario.vacation)
        scenario.assign(nil, to: Scenario.holidays)
        scenario.calendars = [Scenario.work, Scenario.commute]
        #expect(scenario.assignment.missing.isEmpty)
        #expect(try week.target == "40")
    }

    @Test
    mutating func `[SR-a8ccaacbc4eb/AK-rc7r] without its role a missing calendar blocks nothing`()
        throws
    {
        scenario.assign(.work, to: Scenario.household)
        scenario.calendars = [Scenario.household] + scenario.calendars.dropFirst()
        hasNoNumber(in: .week)
        scenario.assign(nil, to: Scenario.work)
        #expect(try week.actual == "2")
    }

    @Test
    mutating func `[SR-156a9dad08c5/AK-j88j] [SR-156a9dad08c5/AK-hq4w] holidays are asked for`() {
        for (title, day) in [("New Year", Day.monday), ("Good Friday", .friday)] {
            scenario.addAllDay(title, on: day...day, in: Scenario.holidays)
        }
        #expect(needsHolidays)
        scenario.select("Good Friday", in: .holidays)
        #expect(!needsHolidays)
        scenario.select("Good Friday", in: .holidays, isSelected: false)
        #expect(needsHolidays)
    }

    @Test
    mutating func `[SR-156a9dad08c5/AK-r427] a title that no holiday has is no answer`() {
        scenario.select("Christmas Day", in: .holidays)
        #expect(!needsHolidays)
        scenario.addAllDay("Weihnachten", on: .monday ... .monday, in: Scenario.holidays)
        #expect(needsHolidays)
        // Neither a day of vacation nor a timed event with this title is a holiday.
        scenario.addAllDay("Christmas Day", on: .tuesday ... .tuesday)
        scenario.add("Christmas Day", on: .friday, at(9)..<at(10), in: Scenario.holidays)
        #expect(needsHolidays)
    }

    @Test
    mutating func `without a holiday no holiday has to be selected`() {
        #expect(!needsHolidays)
        scenario.addAllDay("Good Friday", on: .friday ... .friday, in: Scenario.holidays)
        scenario.assign(nil, to: Scenario.holidays)
        #expect(!needsHolidays)
    }

    private func hasNoNumber(in unit: Period.Unit) {
        let period = Period(unit, containing: .monday)
        let evaluation = scenario.evaluation(of: period.days)
        let summary = evaluation.summary(of: period)
        #expect(summary != nil)
        #expect(summary?.actual == nil)
        #expect(summary?.target == nil)
        #expect(summary?.attendance == nil)
        #expect(evaluation.record(of: .monday) == nil)
    }
}
