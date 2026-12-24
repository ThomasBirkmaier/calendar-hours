import HoursCore
import Testing

@Suite("Treat events with a commute title as commute events")
struct CommuteTests {
    private var scenario = Scenario()

    private var week: ReportText {
        get throws { try scenario.shows(.week, of: .monday) }
    }

    init() {
        scenario.select("Office commute", in: .commute)
    }

    @Test
    mutating func `[SR-5dabffee0209/AK-npkn] commute time is not working time`() throws {
        scenario.add("Office commute", on: .monday, at(7, 15)..<at(8))
        scenario.add("Project work", on: .monday, at(8)..<at(12))
        #expect(try week.actual == "4.0")
    }

    @Test
    mutating func `[SR-5dabffee0209/AK-ssj8] upper and lower case make no difference`() throws {
        scenario.add("office commute", on: .monday, at(17)..<at(17, 45))
        #expect(try week.actual == "0.0")
    }

    @Test
    mutating func `spaces at the ends of a title make no difference`() throws {
        scenario.add(" Office commute ", on: .monday, at(17)..<at(17, 45))
        #expect(try week.actual == "0.0")
    }

    @Test
    mutating func `[SR-5dabffee0209/AK-ffcf] a title that only starts alike is work`() throws {
        scenario.add("Office commute planning", on: .monday, at(9)..<at(10))
        #expect(try week.actual == "1.0")
    }

    @Test
    mutating func `[SR-5dabffee0209/AK-sx67] without a commute title everything is work`() throws {
        scenario.select("Office commute", in: .commute, isSelected: false)
        scenario.add("Office commute", on: .monday, at(7)..<at(8))
        #expect(try week.actual == "1.0")
    }
}
