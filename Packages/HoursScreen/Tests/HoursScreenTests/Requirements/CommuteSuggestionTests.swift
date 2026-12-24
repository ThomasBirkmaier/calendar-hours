import HoursCore
import Testing

@testable import HoursScreen

/// What the choice of the commute titles suggests as long as none is selected.
struct CommuteSuggestionTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)

    private var suggested: [String] { scenario.titles(for: .commute, .suggested) }

    init() {
        scenario.select("Commute", in: .commute, isSelected: false)
        scenario.add("Project work", on: monday, at(8)..<at(12))
    }

    @Test
    mutating func `[SR-295d8f228e62/AK-ndfw] only a title with a commute word is suggested`() {
        scenario.add("Office commute", on: monday, at(7)..<at(8))
        #expect(suggested == ["Office commute"])
        let choice = scenario.titles(for: .commute).choices.content?.first
        #expect(choice?.state.mark == "suggested")
        #expect(choice?.spoken == "Office commute, suggested, once this year, from 07:00")
    }

    @Test
    mutating func `[SR-295d8f228e62/AK-xf7z] a commute word can stand beside signs`() {
        scenario.add("Zug: Fahrt ins Büro", on: monday, at(7)..<at(8))
        #expect(suggested == ["Zug: Fahrt ins Büro"])
    }

    @Test
    mutating func `[SR-295d8f228e62/AK-sxv8] a part of a word is no commute word`() {
        scenario.add("Training", on: monday, at(7)..<at(8))
        #expect(suggested.isEmpty && scenario.titles(for: .commute, .open).count == 2)
    }

    @Test
    mutating func `[SR-12ff0158f242/AK-k5qt] [SR-12ff0158f242/AK-yr9d] a tap confirms it`() throws {
        scenario.add("Office commute", on: monday, at(7)..<at(8))
        #expect(scenario.week().hours.actual == .known("5"))
        #expect(scenario.sentences.contains("On site when I see [choose a title]"))
        try scenario.tap("Office commute", for: .commute)
        #expect(scenario.titles(for: .commute, .chosen) == ["Office commute"])
        #expect(scenario.week().hours.actual == .known("4") && suggested.isEmpty)
    }

    @Test
    mutating func `other lists suggest nothing`() {
        scenario.addAllDay("Train strike", on: monday...monday, in: Scenario.work)
        scenario.select("Sick", in: .sickness, isSelected: false)
        #expect(scenario.titles(for: .sickness, .open) == ["Train strike"])
    }
}
