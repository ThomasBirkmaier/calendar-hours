import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The question for the on-site goal, which follows the settings on show and not the reading.
struct GoalQuestionTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)

    init() {
        scenario.add("Office commute", on: monday, at(7)..<at(8))
        scenario.select("Commute", in: .commute, isSelected: false)
    }

    /// Returns what a screen shows with facts that a reading by older settings gives.
    private func page(on screen: Screen, _ facts: Facts) -> SettingsPage? {
        let time = screen.restsFrom(at: start)
        let shown = ShownSettings(scenario.settings, scenario.memory, on: screen, facts, at: time)
        return HomePage(screen, at: time, shown, facts, .british).settings
    }

    /// Taps the word for the goal, which is the last one, and lets the screen follow what is known.
    private func tapGoal(on screen: inout Screen, _ facts: Facts) throws {
        let sentence = try #require(page(on: screen, facts)?.sentences.last)
        #expect(sentence.written == "Goal on site is [off]")
        screen.take(try #require(sentence.words.first).step, at: start)
        screen.follow(facts, at: start)
    }

    @Test
    mutating func `it opens at the first start, before a suggested commute counts`() throws {
        scenario.settings = SettingsDocument()
        scenario.calendars = ["Work"]
        scenario.events = []
        scenario.add("Office commute", on: monday, at(7)..<at(8), in: "Work")
        // Nobody has confirmed anything, so a reading by what is set knows no commute title.
        let facts = scenario.facts
        var screen = Screen(facts, room: Screen.on().room)
        screen.openSettingsAtFirstStart(scenario.settings, facts, at: start)
        try tapGoal(on: &screen, facts)
        guard case .goal = page(on: screen, facts)?.question else {
            Issue.record("The goal is not open.")
            return
        }
        // It stays open once the reading follows the settings on show.
        let shown = ShownSettings(scenario.settings, scenario.memory, on: screen, facts, at: start)
        scenario.settings = shown.document
        screen.follow(scenario.facts, at: start)
        #expect(screen.place.countsDaysOnSite && screen.place.open == .settings(.goal))
    }

    @Test
    mutating func `it opens after the first title, before the next reading is there`() throws {
        let old = scenario.facts
        var screen = Screen(old, room: Screen.on().room)
        screen.take(.tap(.settings(.titles(.commute))), at: start)
        try scenario.tap("Office commute", for: .commute)
        try tapGoal(on: &screen, old)
        #expect(page(on: screen, old)?.question != nil)
        screen.follow(scenario.facts, at: start)
        #expect(page(on: screen, scenario.facts)?.question != nil)
    }

    @Test
    mutating func `it closes when the last title goes, and does not come back on its own`() {
        scenario.select("Office commute", in: .commute)
        let used = scenario.facts
        var screen = Screen(used, room: Screen.on().room)
        screen.take(.tap(.settings(.goal)), at: start)
        #expect(page(on: screen, used)?.question != nil)
        scenario.select("Office commute", in: .commute, isSelected: false)
        // The settings are ahead of the reading.
        #expect(page(on: screen, used)?.question == nil)
        screen.follow(scenario.facts, at: start)
        #expect(screen.place.open == .settings(nil))
        screen.follow(used, at: start)
        #expect(screen.place.open == .settings(nil))
    }
}
