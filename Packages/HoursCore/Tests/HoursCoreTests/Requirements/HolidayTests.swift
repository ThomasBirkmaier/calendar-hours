import HoursCore
import Testing

@Suite("Treat non-working holidays as days off")
struct HolidayTests {
    private var scenario = Scenario()

    private var target: String? {
        scenario.shows(.week, of: .monday).target
    }

    init() throws {
        try scenario.setTarget(40, from: .january2027)
        scenario.rules.nonWorkingHolidays = [EventTitle("All Saints' Day")]
    }

    @Test
    mutating func `[SR-a0c522aab687/AK-r0rb] a selected holiday is off`() {
        scenario.addAllDay("All Saints' Day", on: .monday ... .monday, in: Scenario.holidays)
        #expect(target == "32.0")
    }

    @Test
    mutating func `[SR-a0c522aab687/AK-x5wm] a holiday that is not selected is no day off`() {
        scenario.addAllDay("Carnival Monday", on: .monday ... .monday, in: Scenario.holidays)
        #expect(target == "40.0")
    }

    @Test
    mutating func `[SR-a0c522aab687/AK-qc0y] a holiday on a Saturday changes nothing`() {
        scenario.addAllDay("All Saints' Day", on: .saturday ... .saturday, in: Scenario.holidays)
        #expect(target == "40.0")
    }

    @Test
    mutating func `[SR-a0c522aab687/AK-j5pj] a holiday in the vacation counts once`() {
        scenario.addAllDay("All Saints' Day", on: .monday ... .monday, in: Scenario.holidays)
        scenario.addAllDay("Away", on: .monday ... .monday)
        #expect(target == "32.0")
    }
}
