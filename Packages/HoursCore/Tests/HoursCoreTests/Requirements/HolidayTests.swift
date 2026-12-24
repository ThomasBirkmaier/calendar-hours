import HoursCore
import Testing

@Suite("Treat non-working holidays as days off")
struct HolidayTests {
    private var scenario = Scenario()

    private var target: String? {
        get throws { try scenario.shows(.week, of: .monday).target }
    }

    init() throws {
        try scenario.setTarget(40, from: .january2027)
        scenario.select("All Saints' Day", in: .holidays)
    }

    @Test
    mutating func `[SR-a0c522aab687/AK-r0rb] a selected holiday is off`() throws {
        scenario.addAllDay("All Saints' Day", on: .monday ... .monday, in: Scenario.holidays)
        #expect(try target == "32.0")
    }

    @Test
    mutating func `[SR-a0c522aab687/AK-x5wm] a holiday that is not selected is no day off`() throws
    {
        scenario.addAllDay("Carnival Monday", on: .monday ... .monday, in: Scenario.holidays)
        #expect(try target == "40.0")
    }

    @Test
    mutating func `[SR-a0c522aab687/AK-qc0y] a holiday on a Saturday changes nothing`() throws {
        scenario.addAllDay("All Saints' Day", on: .saturday ... .saturday, in: Scenario.holidays)
        #expect(try target == "40.0")
    }

    @Test
    mutating func `[SR-a0c522aab687/AK-j5pj] a holiday in the vacation counts once`() throws {
        scenario.addAllDay("All Saints' Day", on: .monday ... .monday, in: Scenario.holidays)
        scenario.addAllDay("Away", on: .monday ... .monday)
        #expect(try target == "32.0")
    }
}
