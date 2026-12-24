import HoursCore
import Testing

@Suite("Offer the titles for the selections")
struct TitleOptionTests {
    private var scenario = Scenario()

    @Test
    mutating func `[SR-bf6a1a07eceb/AK-mzc6] each title of a timed work event is offered once`() {
        scenario.add("Project work", on: .monday, at(8)..<at(12))
        scenario.add("Office commute", on: .monday, at(7)..<at(8))
        scenario.add("Office commute", on: .tuesday, at(7)..<at(8))
        let offered = options(for: .commute)
        #expect(offered.map(\.title.text) == ["Office commute", "Project work"])
        #expect(offered.map(\.count) == [2, 1])
    }

    @Test
    mutating func `[SR-bf6a1a07eceb/AK-xchn] titles of other calendars are no commute`() {
        scenario.add("Office commute", on: .monday, at(7)..<at(8))
        scenario.add("Running", on: .monday, at(18)..<at(19), in: Scenario.training)
        let offered = options(for: .commute)
        #expect(offered.map(\.title.text) == ["Office commute"])
    }

    @Test
    mutating func `[SR-fe5adc101f1a/AK-c1dt] each title of an all-day work event is offered once`()
    {
        scenario.addAllDay("Trade fair", on: .monday ... .monday, in: Scenario.work)
        scenario.addAllDay("Sick", on: .tuesday ... .tuesday, in: Scenario.work)
        scenario.addAllDay("Sick", on: .friday ... .friday, in: Scenario.work)
        let offered = options(for: .sickness)
        #expect(offered.map(\.title.text) == ["Sick", "Trade fair"])
    }

    @Test
    mutating func `[SR-fe5adc101f1a/AK-skm8] a timed work event is no sickness`() {
        scenario.add("Project work", on: .monday, at(8)..<at(12))
        #expect(options(for: .sickness).isEmpty)
    }

    @Test
    mutating func `[SR-402f3c572567/AK-x2xx] each holiday is offered once`() {
        for year in 2_026...2_028 {
            let month = Month(3, of: year)
            scenario.addAllDay("Good Friday", on: month.days, in: Scenario.holidays)
            scenario.addAllDay("Carnival Monday", on: month.days, in: Scenario.holidays)
        }
        let offered = options(for: .holidays)
        #expect(offered.map(\.title.text) == ["Carnival Monday", "Good Friday"])
    }

    @Test
    mutating func `only all-day events of a holiday calendar are holidays`() {
        scenario.addAllDay("Away", on: .monday ... .monday)
        scenario.add("Opening hours", on: .monday, at(8)..<at(9), in: Scenario.holidays)
        #expect(options(for: .holidays).isEmpty)
    }

    @Test
    mutating func `an all-day event is no commute`() {
        scenario.addAllDay("Trade fair", on: .monday ... .monday, in: Scenario.work)
        #expect(options(for: .commute).isEmpty)
    }

    @Test
    mutating func `an all-day event of another calendar is no sickness`() {
        scenario.addAllDay("Away", on: .monday ... .monday)
        #expect(options(for: .sickness).isEmpty)
    }

    @Test
    mutating func `[SR-bf6a1a07eceb/AK-m3s8] titles that mean the same are offered once`() {
        scenario.add("office commute", on: .monday, at(7)..<at(8))
        scenario.add("Office commute ", on: .tuesday, at(7)..<at(8))
        let offered = options(for: .commute)
        #expect(offered.map(\.count) == [2])
    }

    @Test
    mutating func `[SR-bf6a1a07eceb/AK-h8ck] a selected commute title stays`() {
        scenario.select("Former title", in: .commute)
        let offered = options(for: .commute)
        #expect(offered.map(\.title.text) == ["Former title"])
        #expect(offered.map(\.count) == [0])
        #expect(offered.map(\.isSelected) == [true])
    }

    @Test
    mutating func `[SR-fe5adc101f1a/AK-v4v0] a selected sick title stays`() {
        scenario.select("Former title", in: .sickness)
        #expect(options(for: .sickness).map(\.isSelected) == [true])
    }

    @Test
    mutating func `[SR-402f3c572567/AK-v15k] a selected holiday stays`() {
        scenario.select("Former title", in: .holidays)
        #expect(options(for: .holidays).map(\.isSelected) == [true])
    }

    @Test
    mutating func `[SR-bf6a1a07eceb/AK-k399] [SR-bf6a1a07eceb/AK-v4nd] titles are selected`() {
        scenario.add("Project work", on: .monday, at(8)..<at(12))
        scenario.add("Office commute", on: .monday, at(7)..<at(8))
        #expect(options(for: .commute).map(\.isSelected) == [false, false])
        scenario.select("office commute", in: .commute)
        scenario.select("Project work", in: .commute)
        #expect(options(for: .commute).map(\.isSelected) == [true, true])
    }

    @Test
    mutating func `[SR-bf6a1a07eceb/AK-b2b1] a selection can be taken back`() {
        scenario.add("Project work", on: .monday, at(8)..<at(12))
        scenario.select("Project work", in: .commute)
        scenario.select("Project work", in: .commute, isSelected: false)
        #expect(options(for: .commute).map(\.isSelected) == [false])
    }

    private func options(for list: TitleList) -> [TitleOption] {
        TitleOption.options(for: list, in: scenario.events, rules: scenario.rules)
    }
}
