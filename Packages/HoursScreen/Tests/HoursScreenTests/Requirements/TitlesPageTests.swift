import HoursCore
import Testing

@testable import HoursScreen

/// The titles that the settings offer for commutes, sick days and holidays.
struct TitlesPageTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)

    init() {
        scenario.select("Commute", in: .commute, isSelected: false)
        scenario.select("Sick", in: .sickness, isSelected: false)
    }

    private func offered(for list: TitleList) -> [String] {
        scenario.titles(for: list).choices.content?.map(\.title) ?? []
    }

    private mutating func addAllDay(_ titles: String..., in calendar: String) {
        for title in titles { scenario.addAllDay(title, on: monday...monday, in: calendar) }
    }

    /// Adds a commute there and back and the work between them.
    private mutating func addWork() {
        scenario.add("Project work", on: monday, at(8)..<at(12))
        scenario.add("Office commute", on: monday, at(7)..<at(8))
        scenario.add("Office commute", on: monday, at(17)..<at(18))
    }

    /// Taps some titles one after the other and returns those that are then on show as chosen, in
    /// the order of the alphabet.
    private mutating func tap(_ titles: String..., for list: TitleList) throws -> [String] {
        for title in titles { try scenario.tap(title, for: list) }
        let chosen = scenario.titles(for: list, .chosen)
        #expect(scenario.settings.titles(in: list) == Set(chosen.map(EventTitle.init)))
        return chosen.sorted()
    }

    @Test
    mutating func `[SR-bf6a1a07eceb/AK-mzc6] [SR-bf6a1a07eceb/AK-k399] each title is offered`() {
        addWork()
        #expect(offered(for: .commute) == ["Office commute", "Project work"])
        #expect(scenario.titles(for: .commute, .chosen).isEmpty)
    }

    @Test
    mutating func `[SR-bf6a1a07eceb/AK-xchn] only the calendar of the work offers commutes`() {
        addWork()
        scenario.calendars.append("Training")
        scenario.add("Running", on: monday, at(19)..<at(20), in: "Training")
        #expect(offered(for: .commute) == ["Office commute", "Project work"])
    }

    @Test
    mutating func `[SR-bf6a1a07eceb/AK-m3s8] titles that mean the same are offered once`() {
        scenario.add("Office commute", on: monday, at(7)..<at(8))
        scenario.add("office commute", on: monday, at(17)..<at(18))
        let choices = scenario.titles(for: .commute).choices.content
        #expect(choices?.count == 1)
        #expect(choices?.first?.evidence?.text == "2 times this year, from 07:00")
    }

    @Test
    mutating func `[SR-bf6a1a07eceb/AK-v4nd] [SR-bf6a1a07eceb/AK-b2b1] ways are chosen`() throws {
        addWork()
        let both = ["Office commute", "Project work"]
        #expect(try tap("Office commute", "Project work", for: .commute) == both)
        #expect(try tap("Office commute", for: .commute) == ["Project work"])
    }

    @Test
    mutating func `[SR-fe5adc101f1a/AK-c1dt] [SR-fe5adc101f1a/AK-r9cp] each title is offered`() {
        addAllDay("Sick", "Trade fair", "Sick", in: Scenario.work)
        #expect(offered(for: .sickness) == ["Sick", "Trade fair"])
        #expect(scenario.titles(for: .sickness, .chosen).isEmpty)
    }

    @Test
    mutating func `[SR-fe5adc101f1a/AK-skm8] a timed event offers no sick title`() {
        addWork()
        addAllDay("Sick", in: Scenario.work)
        #expect(offered(for: .sickness) == ["Sick"])
    }

    @Test
    mutating func `[SR-fe5adc101f1a/AK-vf8t] [SR-fe5adc101f1a/AK-f5n9] days are chosen`() throws {
        addAllDay("Sick", "Child sick", in: Scenario.work)
        #expect(try tap("Sick", "Child sick", for: .sickness) == ["Child sick", "Sick"])
        #expect(try tap("Sick", for: .sickness) == ["Child sick"])
    }

    @Test
    mutating func `[SR-402f3c572567/AK-x2xx] [SR-402f3c572567/AK-p1g2] each title is offered`() {
        for year in 2_025...2_027 {
            let (carnival, easter) = (Day(16, 2, year), Day(3, 4, year))
            scenario.addAllDay("Good Friday", on: easter...easter, in: Scenario.holidays)
            scenario.addAllDay("Carnival Monday", on: carnival...carnival, in: Scenario.holidays)
        }
        #expect(offered(for: .holidays) == ["Carnival Monday", "Good Friday"])
        #expect(scenario.titles(for: .holidays, .chosen).isEmpty)
    }

    @Test
    mutating func `[SR-402f3c572567/AK-rmvx] [SR-402f3c572567/AK-ctm2] days are chosen`() throws {
        addAllDay("Good Friday", "Easter Monday", in: Scenario.holidays)
        let both = ["Easter Monday", "Good Friday"]
        #expect(try tap("Good Friday", "Easter Monday", for: .holidays) == both)
        #expect(try tap("Good Friday", for: .holidays) == ["Easter Monday"])
    }

    @Test
    mutating func `[SR-bf6a1a07eceb/AK-h8ck] a commute title stays without events`() {
        scenario.select("Office commute", in: .commute)
        #expect(scenario.titles(for: .commute, .chosen) == ["Office commute"])
    }

    @Test
    mutating func `[SR-fe5adc101f1a/AK-v4v0] a sick title stays without events`() {
        scenario.select("Sick", in: .sickness)
        #expect(scenario.titles(for: .sickness, .chosen) == ["Sick"])
    }

    @Test
    mutating func `[SR-402f3c572567/AK-v15k] a holiday stays without events`() {
        scenario.select("Good Friday", in: .holidays)
        #expect(scenario.titles(for: .holidays, .chosen) == ["Good Friday"])
    }
}
