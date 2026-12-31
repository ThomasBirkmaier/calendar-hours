import HoursCore
import Testing

@Suite("What the calendars say about a day")
struct DayRecordTests {
    private var scenario = Scenario()

    private var monday: DayRecord {
        get throws { try scenario.record(of: .monday) }
    }

    init() {
        scenario.select("Sick", in: .sickness)
        scenario.select("Epiphany", in: .holidays)
    }

    @Test
    mutating func `a holiday counts before sickness and sickness before vacation`() throws {
        scenario.addAllDay("Away", on: .monday ... .friday)
        #expect(try monday.dayOff?.reason == .vacation)
        scenario.addAllDay("Sick", on: .monday ... .monday, in: Scenario.work)
        #expect(try monday.dayOff?.reason == .sickness)
        scenario.addAllDay("Epiphany", on: .monday ... .monday, in: Scenario.holidays)
        #expect(try monday.dayOff?.reason == .holiday)
        scenario.addAllDay("Hiking", on: .monday ... .monday)
        #expect(try monday.dayOff?.title == EventTitle("Epiphany"))
    }

    @Test
    mutating func `of two events for the same reason the first one names it`() throws {
        scenario.addAllDay("Away", on: .monday ... .friday)
        scenario.addAllDay("Hiking", on: .monday ... .monday)
        #expect(try monday.dayOff?.title == EventTitle("Away"))
    }

    @Test
    mutating func `a weekend has no target, no reason and no attendance`() throws {
        try scenario.setTarget(40, from: .january2027)
        scenario.assign(.commute, to: Scenario.commute)
        scenario.addWork(on: [.saturday])
        scenario.addAllDay("Away", on: .monday ... .sunday)
        let saturday = try scenario.record(of: .saturday)
        #expect(saturday.day == .saturday)
        #expect(saturday.actual == .hours(8))
        #expect(saturday.target == nil)
        #expect(saturday.dayOff == nil)
        #expect(saturday.attendance == nil)
    }

    @Test
    mutating func `[SR-35dc69d63569/AK-xhxq] only the day an event starts on is recorded`() throws {
        scenario.assign(.commute, to: Scenario.commute)
        scenario.add("Train", on: .monday, at(23)..<at(25), in: Scenario.commute)
        scenario.add("Project", on: .wednesday, at(22)..<at(26))
        let days = try (Day.monday ... .friday).map { try scenario.record(of: $0) }
        #expect(days.map(\.attendance) == [.onSite, nil, .atHome, nil, nil])
        #expect(days.map(\.actual) == [.zero, .zero, .hours(2), .hours(2), .zero])
    }

    @Test
    mutating func `[SR-bd72cb1b3771/AK-bbfk] a day off with a commute is on site`() throws {
        scenario.assign(.commute, to: Scenario.commute)
        scenario.addCommute(on: [.monday])
        scenario.addAllDay("Away", on: .monday ... .monday)
        #expect(try monday.attendance == .onSite)
        #expect(try monday.dayOff?.title == EventTitle("Away"))
    }

    @Test
    mutating func `days that are not evaluated have no figures`() throws {
        try scenario.setTarget(40, from: .january2027)
        scenario.assign(.commute, to: Scenario.commute)
        scenario.addWork(on: .monday ... .sunday)
        scenario.add("Running", on: .monday, at(18)..<at(19), in: Scenario.training)
        let evaluation = scenario.evaluation(of: .monday ... .sunday)
        let january = Period(.month, containing: .monday)
        let goal = OnSiteGoal(percent: 60)
        #expect(evaluation.record(of: .sunday.advanced(by: 1)) == nil)
        #expect(evaluation.summary(of: january) == nil)
        #expect(evaluation.target(of: january, upTo: .monday) == nil)
        #expect(evaluation.titles(of: Scenario.training, in: january).isEmpty)
        #expect(evaluation.titles(of: nil, in: january).isEmpty)
        let remaining = evaluation.remainingDays(
            in: .january2027,
            goal: try #require(goal),
            today: .monday,
        )
        #expect(remaining == nil)
        #expect(evaluation.summary(of: Period(.week, containing: .monday))?.actual == .hours(56))
    }
}
