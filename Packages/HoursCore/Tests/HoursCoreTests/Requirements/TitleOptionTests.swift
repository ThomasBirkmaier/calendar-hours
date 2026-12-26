import HoursCore
import Testing

@Suite("Offer the titles for the selections")
struct TitleOptionTests {
    private var scenario = Scenario()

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
    mutating func `an all-day event of another calendar is no sickness`() {
        scenario.addAllDay("Away", on: .monday ... .monday)
        #expect(options(for: .sickness).isEmpty)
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
    mutating func `titles that mean the same are offered once`() {
        scenario.addAllDay("sick", on: .monday ... .monday, in: Scenario.work)
        scenario.addAllDay("Sick ", on: .tuesday ... .tuesday, in: Scenario.work)
        #expect(options(for: .sickness).map(\.title.text) == ["Sick "])
    }

    @Test
    mutating func `[SR-fe5adc101f1a/AK-r9cp] [SR-fe5adc101f1a/AK-vf8t] titles are selected`() {
        scenario.addAllDay("Sick", on: .monday ... .monday, in: Scenario.work)
        scenario.addAllDay("Child sick", on: .tuesday ... .tuesday, in: Scenario.work)
        #expect(options(for: .sickness).map(\.isSelected) == [false, false])
        scenario.select("child sick", in: .sickness)
        scenario.select("Sick", in: .sickness)
        #expect(options(for: .sickness).map(\.isSelected) == [true, true])
    }

    @Test
    mutating func `[SR-fe5adc101f1a/AK-f5n9] a selection can be taken back`() {
        scenario.addAllDay("Sick", on: .monday ... .monday, in: Scenario.work)
        scenario.select("Sick", in: .sickness)
        scenario.select("Sick", in: .sickness, isSelected: false)
        #expect(options(for: .sickness).map(\.isSelected) == [false])
    }

    private func options(for list: TitleList) -> [TitleOption] {
        TitleOption.options(for: list, in: scenario.events, rules: scenario.rules)
    }
}
