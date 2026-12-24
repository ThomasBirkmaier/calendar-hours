import HoursCore
import Testing

@Suite("Treat events with a commute title as commute events")
struct CommuteTests {
    private var scenario = Scenario()

    private var week: ReportText {
        scenario.shows(.week, of: .monday)
    }

    init() {
        scenario.rules.commuteTitles = [EventTitle("Office commute")]
    }

    @Test
    mutating func `[SR-5dabffee0209/AK-npkn] commute time is not working time`() {
        scenario.add("Office commute", on: .monday, at(7, 15)..<at(8))
        scenario.add("Project work", on: .monday, at(8)..<at(12))
        #expect(week.actual == "4.0")
    }

    @Test
    mutating func `[SR-5dabffee0209/AK-ssj8] upper and lower case make no difference`() {
        scenario.add("office commute", on: .monday, at(17)..<at(17, 45))
        #expect(week.actual == "0.0")
    }

    @Test
    mutating func `spaces at the ends of a title make no difference`() {
        scenario.add(" Office commute ", on: .monday, at(17)..<at(17, 45))
        #expect(week.actual == "0.0")
    }

    @Test
    mutating func `[SR-5dabffee0209/AK-ffcf] a title that only starts alike is work`() {
        scenario.add("Office commute planning", on: .monday, at(9)..<at(10))
        #expect(week.actual == "1.0")
    }

    @Test
    mutating func `[SR-5dabffee0209/AK-sx67] without a commute title everything is work`() {
        scenario.rules.commuteTitles = []
        scenario.add("Office commute", on: .monday, at(7)..<at(8))
        #expect(week.actual == "1.0")
    }
}
