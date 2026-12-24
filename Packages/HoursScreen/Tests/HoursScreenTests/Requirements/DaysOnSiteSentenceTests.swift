import HoursCore
import Testing

@testable import HoursScreen

/// The sentence of the settings that leads to the commute titles, and the goal behind them.
struct DaysOnSiteSentenceTests {
    private static let sentence = "Days on site are [not counted]"

    private var scenario = Scenario()

    init() {
        scenario.setGoal(60)
        scenario.addCommute(on: Day(13, 10, 2_026))
    }

    /// Clears the selection of the only commute title.
    private mutating func clear() throws {
        try scenario.tap("Commute", for: .commute)
    }

    @Test
    mutating func `[SR-bbfacb6796b7/AK-pp6f] without a commute title it says so`() throws {
        try clear()
        #expect(scenario.sentences.contains(Self.sentence))
        let word = scenario.settingsPage.sentences.first { $0.id == .titles(.commute) }?.words.first
        #expect(word?.spoken == "Days on site are not counted" && word?.isMissing == false)
    }

    @Test
    mutating func `[SR-bbfacb6796b7/AK-v94n] a tap on it offers the titles`() throws {
        try clear()
        let page = scenario.home(after: [.tap(.settings(nil))]).settings
        let word = page?.sentences.flatMap(\.words).first { $0.text == "not counted" }
        let open = scenario.home(after: [.tap(.settings(nil)), word?.step]).settings
        guard case .titles(let titles) = open?.question else {
            Issue.record("The selection of the titles is not open.")
            return
        }
        #expect(titles.choices.content?.map(\.title) == ["Commute"])
        #expect(open?.sentences.flatMap(\.words).filter(\.isOpen).map(\.text) == ["not counted"])
    }

    @Test
    func `[SR-bbfacb6796b7/AK-qnh6] with a commute title it is not there`() {
        #expect(!scenario.sentences.contains(Self.sentence))
        #expect(scenario.sentences.contains("On site when I see [Commute]"))
    }

    @Test
    mutating func `[SR-d8f529bfdd5e/AK-rvj6] the goal comes back with a commute title`() throws {
        let goal = "Goal on site is [60\u{202F}%] a month"
        #expect(scenario.sentences.last == goal)
        try clear()
        #expect(!scenario.sentences.contains(goal))
        try scenario.tap("Commute", for: .commute)
        #expect(scenario.sentences.last == goal && scenario.row(.month).onSite?.goal == 0.6)
    }
}
