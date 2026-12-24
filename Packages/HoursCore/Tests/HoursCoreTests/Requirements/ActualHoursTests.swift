import HoursCore
import Testing

@Suite("Show the actual hours of the week")
struct ActualHoursTests {
    private var scenario = Scenario()

    private var week: ReportText {
        scenario.shows(.week, of: .monday)
    }

    @Test
    mutating func `[SR-b2fd07b05821/AK-ssqn] the events of two days add up`() {
        scenario.add("Project", on: .monday, at(9)..<at(12))
        scenario.add("Project", on: .tuesday, at(13)..<at(15, 30))
        #expect(week.actual == "5.5")
    }

    @Test
    mutating func `[SR-b2fd07b05821/AK-pg3k] another calendar does not count`() {
        scenario.add("Project", on: .monday, at(9)..<at(12))
        scenario.add("Running", on: .monday, at(13)..<at(15), in: Scenario.training)
        #expect(week.actual == "3.0")
    }

    @Test
    mutating func `[SR-b2fd07b05821/AK-c7c2] past and future events both count`() {
        scenario.add("Project", on: .monday, at(8)..<at(16))
        scenario.add("Project", on: .thursday, at(8)..<at(16))
        #expect(week.actual == "16.0")
    }

    @Test
    mutating func `[SR-b2fd07b05821/AK-xfw5] overlapping events count once`() {
        scenario.add("Project", on: .monday, at(9)..<at(12))
        scenario.add("Meeting", on: .monday, at(11)..<at(13))
        #expect(week.actual == "4.0")
    }

    @Test
    mutating func `an event inside another one adds nothing`() {
        scenario.add("Project", on: .monday, at(9)..<at(12))
        scenario.add("Meeting", on: .monday, at(10)..<at(11))
        #expect(week.actual == "3.0")
    }

    @Test
    mutating func `[SR-b2fd07b05821/AK-rskb] only the part inside the week counts`() {
        scenario.add("Project", on: .monday.advanced(by: -1), at(22)..<at(26))
        #expect(week.actual == "2.0")
    }

    @Test
    mutating func `[SR-b2fd07b05821/AK-pjyh] a Saturday counts`() {
        scenario.add("Project", on: .saturday, at(10)..<at(11))
        #expect(week.actual == "1.0")
    }

    @Test
    mutating func `[SR-b2fd07b05821/AK-frg4] an all-day event does not count`() {
        scenario.addAllDay("Trade fair", on: .monday ... .monday, in: Scenario.work)
        #expect(week.actual == "0.0")
    }

    @Test
    mutating func `[SR-b2fd07b05821/AK-bpy3] three minutes round up to a tenth`() {
        scenario.add("Project", on: .monday, at(9)..<at(9, 3))
        #expect(week.actual == "0.1")
    }
}
