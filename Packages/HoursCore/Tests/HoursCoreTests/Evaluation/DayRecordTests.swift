import HoursCore
import Testing

@Suite("What the calendars say about a day")
struct DayRecordTests {
    private var scenario = Scenario()

    private var monday: DayRecord {
        Evaluation(scenario.events, rules: scenario.rules, clock: scenario.clock)
            .record(of: .monday)
    }

    init() {
        scenario.rules.sickTitles = [EventTitle("Sick")]
        scenario.rules.nonWorkingHolidays = [EventTitle("Epiphany")]
    }

    @Test
    mutating func `a holiday counts before sickness and sickness before vacation`() {
        scenario.addAllDay("Away", on: .monday ... .friday)
        #expect(monday.dayOff?.reason == .vacation)
        scenario.addAllDay("Sick", on: .monday ... .monday, in: Scenario.work)
        #expect(monday.dayOff?.reason == .sickness)
        scenario.addAllDay("Epiphany", on: .monday ... .monday, in: Scenario.holidays)
        #expect(monday.dayOff?.reason == .holiday)
        scenario.addAllDay("Hiking", on: .monday ... .monday)
        #expect(monday.dayOff?.title == EventTitle("Epiphany"))
    }

    @Test
    mutating func `of two events for the same reason the first one names it`() {
        scenario.addAllDay("Away", on: .monday ... .friday)
        scenario.addAllDay("Hiking", on: .monday ... .monday)
        #expect(monday.dayOff?.title == EventTitle("Away"))
    }

    @Test
    mutating func `a weekend has no target, no reason and no attendance`() throws {
        try scenario.setTarget(40, from: .january2027)
        scenario.addWork(on: [.saturday])
        scenario.addAllDay("Away", on: .monday ... .sunday)
        let saturday = Evaluation(scenario.events, rules: scenario.rules, clock: scenario.clock)
            .record(of: .saturday)
        #expect(saturday.day == .saturday)
        #expect(saturday.actual == .hours(8))
        #expect(saturday.target == nil)
        #expect(saturday.dayOff == nil)
        #expect(saturday.attendance == nil)
    }
}
