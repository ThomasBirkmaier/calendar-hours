import HoursCore
import Testing

@Suite("Show hour totals of other calendars")
struct OtherCalendarsTests {
    private var scenario = Scenario()

    private var week: [CalendarID: String] {
        get throws { try scenario.shows(.week, of: .monday).otherCalendars }
    }

    @Test
    mutating func `[SR-a12787a3bdfc/AK-zbfw] the events of a calendar add up`() throws {
        train(on: .tuesday, at(18)..<at(19, 30))
        train(on: .saturday, at(9)..<at(12))
        #expect(try week == [Scenario.training: "4.5"])
    }

    @Test
    mutating func `[SR-a12787a3bdfc/AK-jvz5] overlapping events count once`() throws {
        train(on: .tuesday, at(18)..<at(19))
        train(on: .tuesday, at(18, 30)..<at(19, 30))
        #expect(try week == [Scenario.training: "1.5"])
    }

    @Test
    mutating func `[SR-a12787a3bdfc/AK-x8nn] each calendar has its own total`() throws {
        train(on: .tuesday, at(18)..<at(19))
        scenario.add("Laundry", on: .tuesday, at(18)..<at(19), in: Scenario.household)
        #expect(try week == [Scenario.training: "1.0", Scenario.household: "1.0"])
    }

    @Test
    mutating func `[SR-a12787a3bdfc/AK-xtm2] all-day events have no hours`() throws {
        scenario.addAllDay("Training camp", on: .monday ... .friday, in: Scenario.training)
        #expect(try week.isEmpty)
    }

    @Test
    mutating func `a calendar whose events have no duration has no total`() throws {
        train(on: .tuesday, at(18)..<at(18))
        #expect(try week.isEmpty)
    }

    @Test
    mutating func `[SR-a12787a3bdfc/AK-khbm] calendars with a role have no total`() throws {
        for calendar in [Scenario.work, Scenario.vacation, Scenario.holidays] {
            scenario.add("Event", on: .tuesday, at(18)..<at(19), in: calendar)
        }
        #expect(try week.isEmpty)
    }

    @Test
    mutating func `[SR-a12787a3bdfc/AK-sj23] [SR-a12787a3bdfc/AK-jt55] month and year have totals`()
        throws
    {
        for day in Month.february2027.days.prefix(10) {
            train(on: day, at(18)..<at(20))
        }
        for day in Month.march2027.days.prefix(23) {
            train(on: day, at(8)..<at(18))
        }
        let february = Day(1, in: .february2027)
        let totals = try [Period.Unit.month, .year]
            .map { unit in
                try scenario.shows(unit, of: february).otherCalendars[Scenario.training]
            }
        #expect(totals == ["20.0", "250.0"])
    }

    private mutating func train(on day: Day, _ time: Range<Int>) {
        scenario.add("Running", on: day, time, in: Scenario.training)
    }
}
