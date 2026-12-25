import HoursCore
import Testing

@testable import HoursScreen

/// The sentence of the settings that leads to the commute calendars, and the goal behind them.
struct DaysOnSiteSentenceTests {
    private static let sentence = "Days on site are [not counted]"
    private static let explanation =
        "Commutes in a calendar of their own don’t count as work, and a day with one is on site."

    private var scenario = Scenario()

    init() {
        scenario.setGoal(60)
        scenario.add("Project work", on: Day(13, 10, 2_026), at(8)..<at(12))
        scenario.addCommute(on: Day(13, 10, 2_026))
    }

    /// Taps the only commute calendar, which gives the role to it or takes it away.
    private mutating func tap() throws {
        try scenario.tap(Scenario.commute, for: .commute)
    }

    @Test
    mutating func `[SR-bbfacb6796b7/AK-pp6f] without a commute calendar it says so`() throws {
        try tap()
        #expect(scenario.sentences.contains(Self.sentence))
        let word = scenario.settingsPage.sentences.flatMap(\.words)
            .first { $0.step == .tap(.settings(.calendars(.commute))) }
        #expect(word?.spoken == "Days on site are not counted" && word?.isMissing == false)
    }

    @Test(arguments: [nil, .calendars(.commute)] as [Place.Question?])
    mutating func `only the word that says that nothing is counted is quiet`(
        question: Place.Question?
    ) throws {
        for quiet in [[], ["not counted"]] {
            let page = SettingsPage(scenario.shown, question, scenario.facts, .british)
            #expect(page.sentences.flatMap(\.words).filter(\.isQuiet).map(\.text) == quiet)
            if quiet.isEmpty { try tap() }
        }
    }

    @Test
    mutating func `[SR-bbfacb6796b7/AK-v94n] a tap on it offers the calendars`() throws {
        try tap()
        let page = scenario.home(after: [.tap(.settings(nil))]).settings
        let word = page?.sentences.flatMap(\.words).first { $0.text == "not counted" }
        let open = scenario.home(after: [.tap(.settings(nil)), word?.step]).settings
        guard case .calendars(let calendars) = open?.question else {
            Issue.record("The selection of the calendars is not open.")
            return
        }
        #expect(calendars.choices.content?.map(\.name) == ["Commute", "None"])
        #expect(open?.sentences.flatMap(\.words).filter(\.isOpen).map(\.text) == ["not counted"])
    }

    @Test
    mutating func `[SR-bbfacb6796b7/AK-ds82] the choice says what a commute calendar does`() throws
    {
        try tap()
        scenario.calendars.append("Trips")
        let page = scenario.calendars(for: .commute)
        #expect(page.choices.content?.map(\.name) == ["Commute", "Trips", "None"])
        #expect(page.explanation == Self.explanation && page.note == nil)
        for role in [CalendarRole.work, .vacation, .holidays] {
            #expect(scenario.calendars(for: role).explanation == nil)
        }
        // What it says is so.
        #expect(scenario.week().hours.actual == .known("4") && scenario.week().onSite == nil)
        try tap()
        #expect(scenario.week().hours.actual == .known("4"))
        #expect(scenario.week().onSite?.rate.percent == .known("100%"))
    }

    @Test
    mutating func `[SR-bbfacb6796b7/AK-r4hj] it also does when all calendars are in use`() throws {
        try tap()
        scenario.calendars.removeAll { $0 == Scenario.commute }
        let page = scenario.calendars(for: .commute)
        #expect(page.explanation == Self.explanation && page.note == "All calendars are in use.")
        #expect(page.choices == .known([]))
    }

    @Test
    func `[SR-bbfacb6796b7/AK-syxc] with a commute calendar nothing is explained`() {
        #expect(scenario.chosen(for: .commute) == ["Commute"])
        #expect(scenario.calendars(for: .commute).explanation == nil)
    }

    @Test
    mutating func `a missing commute calendar is one as well`() {
        scenario.removeCalendar(Scenario.commute)
        #expect(scenario.sentences.contains("Commutes are in [Commute]"))
        let word = scenario.settingsPage.sentences[4].words.first
        #expect(word?.spoken == "Commutes are in Commute, missing" && word?.isMissing == true)
        #expect(word?.isQuiet == false)
        let page = scenario.calendars(for: .commute)
        #expect(
            page.explanation == nil && page.choices.content?.first?.spoken == "Commute, missing"
        )
    }

    @Test
    func `[SR-bbfacb6796b7/AK-qnh6] with a commute calendar it is not there`() {
        #expect(!scenario.sentences.contains(Self.sentence))
        #expect(scenario.sentences.contains("Commutes are in [Commute]"))
    }

    @Test
    mutating func `[SR-d8f529bfdd5e/AK-rvj6] the goal comes back with a commute calendar`() throws {
        let goal = "Goal on site is [60%] a month"
        #expect(scenario.sentences.last == goal)
        try tap()
        #expect(!scenario.sentences.contains(goal))
        try tap()
        #expect(scenario.sentences.last == goal && scenario.row(.month).onSite?.goal == 0.6)
    }
}
