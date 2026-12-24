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
        let options = TitleOption.commute(in: scenario.events, rules: scenario.rules)
        #expect(options.map(\.title.text) == ["Office commute", "Project work"])
        #expect(options.map(\.count) == [2, 1])
    }

    @Test
    mutating func `[SR-bf6a1a07eceb/AK-xchn] titles of other calendars are no commute`() {
        scenario.add("Office commute", on: .monday, at(7)..<at(8))
        scenario.add("Running", on: .monday, at(18)..<at(19), in: Scenario.training)
        let options = TitleOption.commute(in: scenario.events, rules: scenario.rules)
        #expect(options.map(\.title.text) == ["Office commute"])
    }

    @Test
    mutating func `[SR-fe5adc101f1a/AK-c1dt] each title of an all-day work event is offered once`()
    {
        scenario.addAllDay("Trade fair", on: .monday ... .monday, in: Scenario.work)
        scenario.addAllDay("Sick", on: .tuesday ... .tuesday, in: Scenario.work)
        scenario.addAllDay("Sick", on: .friday ... .friday, in: Scenario.work)
        let options = TitleOption.sickness(in: scenario.events, rules: scenario.rules)
        #expect(options.map(\.title.text) == ["Sick", "Trade fair"])
    }

    @Test
    mutating func `[SR-fe5adc101f1a/AK-skm8] a timed work event is no sickness`() {
        scenario.add("Project work", on: .monday, at(8)..<at(12))
        #expect(TitleOption.sickness(in: scenario.events, rules: scenario.rules).isEmpty)
    }

    @Test
    mutating func `[SR-402f3c572567/AK-x2xx] each holiday is offered once`() {
        for year in 2_026...2_028 {
            let month = Month(3, of: year)
            scenario.addAllDay("Good Friday", on: month.days, in: Scenario.holidays)
            scenario.addAllDay("Carnival Monday", on: month.days, in: Scenario.holidays)
        }
        let options = TitleOption.holidays(in: scenario.events, rules: scenario.rules)
        #expect(options.map(\.title.text) == ["Carnival Monday", "Good Friday"])
    }

    @Test
    mutating func `only all-day events of a holiday calendar are holidays`() {
        scenario.addAllDay("Away", on: .monday ... .monday)
        scenario.add("Opening hours", on: .monday, at(8)..<at(9), in: Scenario.holidays)
        #expect(TitleOption.holidays(in: scenario.events, rules: scenario.rules).isEmpty)
    }

    @Test
    mutating func `an all-day event is no commute`() {
        scenario.addAllDay("Trade fair", on: .monday ... .monday, in: Scenario.work)
        #expect(TitleOption.commute(in: scenario.events, rules: scenario.rules).isEmpty)
    }

    @Test
    mutating func `an all-day event of another calendar is no sickness`() {
        scenario.addAllDay("Away", on: .monday ... .monday)
        #expect(TitleOption.sickness(in: scenario.events, rules: scenario.rules).isEmpty)
    }
}
