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
        #expect(try week == [Scenario.training: "1", Scenario.household: "1"])
    }

    @Test
    mutating func `[SR-a12787a3bdfc/AK-jxgb] a week without its events gives it no total`() throws {
        train(on: .monday.advanced(by: 7), at(18)..<at(19))
        #expect(try scenario.shows(.year, of: .monday).otherCalendars == [Scenario.training: "1"])
        #expect(try week.isEmpty)
    }

    @Test
    mutating func `[SR-a12787a3bdfc/AK-xtm2] all-day events have no hours`() throws {
        scenario.addAllDay("Training camp", on: .monday ... .friday, in: Scenario.training)
        #expect(try week.isEmpty)
    }

    @Test
    mutating func `some days have their own total, unless one of them is not evaluated`() {
        train(on: .monday, at(18)..<at(19))
        train(on: .tuesday, at(18)..<at(20))
        let evaluation = scenario.evaluation(of: .monday ... .sunday)
        let hours = { evaluation.hours(of: Scenario.training, on: $0) }
        #expect(
            hours(.monday ... .tuesday) == .hours(3) && hours(.tuesday ... .sunday) == .hours(2)
        )
        #expect(hours(.wednesday ... .sunday) == nil && hours(.newYear ... .tuesday) == nil)
        #expect(evaluation.hours(of: Scenario.household, on: .monday ... .tuesday) == nil)
    }

    @Test
    mutating func `a calendar whose events have no duration has a total of nothing`() throws {
        train(on: .tuesday, at(18)..<at(18))
        #expect(try week == [Scenario.training: "0"])
        #expect(events(of: Scenario.training) == ["Running"])
    }

    @Test
    mutating func `[SR-a12787a3bdfc/AK-khbm] calendars with a role have no total`() throws {
        for calendar in [Scenario.work, Scenario.vacation, Scenario.holidays] {
            scenario.add("Event", on: .tuesday, at(18)..<at(19), in: calendar)
        }
        #expect(try week.isEmpty)
    }

    @Test
    mutating func `[SR-73bb906900a3/AK-yhsf] without its role a calendar is an other one`() throws {
        scenario.addWork(on: [.monday])
        #expect(try week.isEmpty)
        scenario.assign(nil, to: Scenario.work)
        #expect(try week == [Scenario.work: "8"])
    }

    @Test
    mutating func `[SR-a12787a3bdfc/AK-x1cr] [SR-a12787a3bdfc/AK-v2kt] month and year have totals`()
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
        #expect(totals == ["20", "250"])
    }

    @Test
    mutating func `[SR-eb5ae3eec25f/AK-jcr4] a total has its events, each one once`() {
        scenario.add(
            "Night ride",
            on: .monday.advanced(by: -1),
            at(22)..<at(50),
            in: Scenario.training,
        )
        scenario.add("Ride", on: .saturday, at(9)..<at(12), in: Scenario.training)
        scenario.add("Run", on: .tuesday, at(18)..<at(19, 30), in: Scenario.training)
        #expect(events(of: Scenario.training) == ["Night ride", "Run", "Ride"])
    }

    @Test
    mutating func `an event stands on each day that it touches`() {
        scenario.add("Night ride", on: .monday, at(22)..<at(26), in: Scenario.training)
        scenario.add("Run", on: .monday, at(6)..<at(7), in: Scenario.training)
        scenario.add("Swim", on: .monday.advanced(by: 2), at(6)..<at(7), in: Scenario.training)
        let evaluation = scenario.evaluation(of: .monday ... .tuesday)
        let titles = (0...2)
            .map { day in
                evaluation.events(of: Scenario.training, on: .monday.advanced(by: day))
                    .map(\.title.text)
            }
        #expect(titles == [["Run", "Night ride"], ["Night ride"], []])
        #expect(evaluation.events(of: Scenario.household, on: .monday).isEmpty)
    }

    @Test
    mutating func `[SR-eb5ae3eec25f/AK-hy0s] an all-day event is not among them`() {
        scenario.addAllDay("Rest week", on: .monday ... .sunday, in: Scenario.training)
        #expect(events(of: Scenario.training).isEmpty)
        #expect(events(of: Scenario.household).isEmpty)
    }

    private func events(of calendar: CalendarID) -> [String] {
        let period = Period(.week, containing: .monday)
        return scenario.evaluation(of: period.days)
            .events(of: calendar, in: period)
            .map(\.title.text)
    }

    private mutating func train(on day: Day, _ time: Range<Int>) {
        scenario.add("Running", on: day, time, in: Scenario.training)
    }
}
