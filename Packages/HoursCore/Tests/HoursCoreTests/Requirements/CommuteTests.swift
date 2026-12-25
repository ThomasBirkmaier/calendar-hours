import HoursCore
import Testing

@Suite("Treat events in a commute calendar as commute events")
struct CommuteTests {
    private var scenario = Scenario()

    private var week: ShownFigures {
        get throws { try scenario.shows(.week, of: .monday) }
    }

    init() {
        scenario.assign(.commute, to: Scenario.commute)
    }

    @Test
    mutating func `[SR-5dabffee0209/AK-npkn] commute time is not working time`() throws {
        scenario.add("Train", on: .monday, at(7, 15)..<at(8), in: Scenario.commute)
        scenario.add("Project work", on: .monday, at(8)..<at(12))
        #expect(try week.actual == "4")
        #expect(try week.attendance == "100")
    }

    @Test
    mutating func `[SR-5dabffee0209/AK-w52j] in the work calendar everything is work`() throws {
        scenario.add("Office commute", on: .monday, at(9)..<at(10))
        #expect(try week.actual == "1")
        #expect(try week.attendance == "0")
    }

    @Test
    mutating func `[SR-5dabffee0209/AK-f0tn] an all-day event is no commute`() throws {
        scenario.addWork(on: [.monday])
        scenario.addAllDay("Office", on: .monday ... .tuesday, in: Scenario.commute)
        #expect(try week.attendance == "0")
        #expect(try scenario.record(of: .monday).events.count == 1)
        #expect(try scenario.record(of: .tuesday).attendance == nil)
    }

    @Test
    mutating func `every calendar with the role holds commutes`() throws {
        scenario.calendars.append(Scenario.household)
        scenario.assign(.commute, to: Scenario.household)
        scenario.addWork(on: .monday ... .thursday)
        scenario.addCommute(on: [.monday])
        scenario.add("Car", on: .tuesday, at(7)..<at(8), in: Scenario.household)
        #expect(try week.attendance == "50")
        #expect(try week.actual == "32")
    }

    @Test
    mutating func `[SR-73bb906900a3/AK-bp8s] a calendar holds commutes once it has the role`()
        throws
    {
        scenario.assign(nil, to: Scenario.commute)
        scenario.addCommute(on: [.monday])
        #expect(try week.otherCalendars == [Scenario.commute: "1"])
        #expect(try scenario.record(of: .monday).attendance == nil)
        scenario.assign(.commute, to: Scenario.commute)
        #expect(try week.otherCalendars.isEmpty)
        #expect(try scenario.record(of: .monday).attendance == .onSite)
    }
}
