import HoursCore
import Testing

@testable import HoursScreen

/// The sentence of the settings that leads to the commute titles, and the goal behind them.
struct DaysOnSiteSentenceTests {
    private static let sentence = "Days on site are [not counted]"
    private static let explanation =
        "Choose the titles of your commute. They don’t count as work, and a day with one is on "
        + "site."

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

    @Test(arguments: [nil, .titles(.commute)] as [Place.Question?])
    mutating func `only the word that says that nothing is counted is quiet`(
        question: Place.Question?
    ) throws {
        for quiet in [[], ["not counted"]] {
            let page = SettingsPage(scenario.shown, question, scenario.facts, .british)
            #expect(page.sentences.flatMap(\.words).filter(\.isQuiet).map(\.text) == quiet)
            if quiet.isEmpty { try clear() }
        }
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
    mutating func `[SR-bbfacb6796b7/AK-ds82] the titles say what a choice does`() throws {
        try clear()
        scenario.add("Project work", on: Day(13, 10, 2_026), at(8)..<at(12))
        let page = scenario.titles(for: .commute)
        #expect(page.choices.content?.map(\.title) == ["Commute", "Project work"])
        #expect(page.explanation == Self.explanation && page.note == nil)
        #expect(scenario.titles(for: .sickness).explanation == nil)
        // What it says is so.
        #expect(scenario.week().hours.actual == .known("4.8"))
        try scenario.tap("Commute", for: .commute)
        #expect(scenario.week().hours.actual == .known("4"))
        #expect(scenario.week().onSite?.rate.percent == .known("100\u{202F}%"))
    }

    @Test
    func `[SR-bbfacb6796b7/AK-syxc] with a commute title nothing is explained`() {
        #expect(scenario.titles(for: .commute, .chosen) == ["Commute"])
        #expect(scenario.titles(for: .commute).explanation == nil)
    }

    @Test
    mutating func `a choice is explained as long as there is one, whatever else is missing`() throws
    {
        try clear()
        scenario.assign(.work, to: "Shifts")
        let page = scenario.titles(for: .commute)
        #expect(page.note == "Calendar missing: Shifts" && page.explanation == Self.explanation)
        scenario.events = []
        #expect(scenario.titles(for: .commute).explanation == nil)
        let unread = TitlesPage(for: .commute, scenario.settings, scenario.unread, .british)
        #expect(unread.explanation == nil)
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
