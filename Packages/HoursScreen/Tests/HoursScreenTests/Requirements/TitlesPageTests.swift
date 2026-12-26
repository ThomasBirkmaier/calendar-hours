import HoursCore
import Testing

@testable import HoursScreen

/// The titles that the settings offer for sick days and holidays.
struct TitlesPageTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)

    init() {
        scenario.select("Sick", in: .sickness, isSelected: false)
    }

    private func offered(for list: TitleList) -> [String] {
        scenario.titles(for: list).choices.content?.map(\.title) ?? []
    }

    private mutating func addAllDay(_ titles: String..., in calendar: String) {
        for title in titles { scenario.addAllDay(title, on: monday...monday, in: calendar) }
    }

    /// Taps some titles one after the other and returns those that are then on show as chosen, in
    /// the order of the alphabet.
    private mutating func tap(_ titles: String..., for list: TitleList) throws -> [String] {
        for title in titles { try scenario.tap(title, for: list) }
        let chosen = scenario.chosenTitles(for: list)
        #expect(scenario.settings.titles(in: list) == Set(chosen.map(EventTitle.init)))
        return chosen.sorted()
    }

    @Test(arguments: TitleList.allCases)
    func `before the first reading there is no title and nothing to say about it`(
        list: TitleList
    ) {
        let page = TitlesPage(for: list, scenario.settings, scenario.unread, .british)
        #expect(page.choices == .waiting && page.all == nil && page.note == nil)
    }

    @Test
    mutating func `[SR-fe5adc101f1a/AK-c1dt] [SR-fe5adc101f1a/AK-r9cp] each title is offered`() {
        addAllDay("Sick", "Trade fair", "Sick", in: Scenario.work)
        #expect(offered(for: .sickness) == ["Sick", "Trade fair"])
        #expect(scenario.chosenTitles(for: .sickness).isEmpty)
    }

    @Test
    mutating func `[SR-fe5adc101f1a/AK-skm8] a timed event offers no sick title`() {
        scenario.add("Project work", on: monday, at(8)..<at(12))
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
        #expect(scenario.chosenTitles(for: .holidays).isEmpty)
    }

    @Test
    mutating func `[SR-402f3c572567/AK-rmvx] [SR-402f3c572567/AK-ctm2] days are chosen`() throws {
        addAllDay("Good Friday", "Easter Monday", in: Scenario.holidays)
        let both = ["Easter Monday", "Good Friday"]
        #expect(try tap("Good Friday", "Easter Monday", for: .holidays) == both)
        #expect(try tap("Good Friday", for: .holidays) == ["Easter Monday"])
    }

    @Test
    mutating func `[SR-fe5adc101f1a/AK-v4v0] a sick title stays without events`() {
        scenario.select("Sick", in: .sickness)
        #expect(scenario.chosenTitles(for: .sickness) == ["Sick"])
    }

    @Test
    mutating func `[SR-402f3c572567/AK-v15k] a holiday stays without events`() {
        scenario.select("Good Friday", in: .holidays)
        #expect(scenario.chosenTitles(for: .holidays) == ["Good Friday"])
    }
}
