import HoursCore
import Testing

@testable import HoursScreen

/// What the app suggests at the first start and what comes of it.
struct FirstStartTests {
    private static let settings = Step.tap(.settings(nil))

    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)

    /// The home screen with the settings open.
    private var figures: HomeFigures? { scenario.home(after: [Self.settings]).figures }
    private var page: SettingsPage? { scenario.home(after: [Self.settings]).settings }
    /// The sentences of the settings.
    private var sentences: [String] { page?.sentences.map(\.written) ?? [] }

    init() {
        scenario.settings = SettingsDocument()
        scenario.calendars = []
    }

    /// Returns the choices behind a word of the settings.
    private func choices(for question: Place.Question) -> QuestionPage? {
        scenario.home(after: [.tap(.settings(question))]).settings?.question
    }

    /// Taps a calendar among the choices for a role.
    private mutating func answer(_ calendar: String, for role: CalendarRole) throws {
        guard case .calendars(let page) = choices(for: .calendars(role)) else { return }
        let choice = page.choices.content?.first { $0.name == calendar }
        scenario.answers.append(try #require(choice).change)
    }

    /// Taps “Start”.
    private mutating func confirm() throws {
        let start = try #require(figures).settings
        #expect(start.text == "Start")
        try scenario.apply(start.change)
        scenario.answers = []
    }

    @Test(arguments: [
        ["Arbeit", "Urlaub", "Deutsche Feiertage", "Training"],
        ["Work", "Vacation", "US Holidays"],
    ])
    mutating func `[SR-81baf2dad1e5/AK-cbq4] [SR-81baf2dad1e5/AK-vy2n] names speak for roles`(
        calendars: [String]
    ) {
        scenario.calendars = calendars
        #expect(
            sentences.prefix(3) == [
                "Work is in [\(calendars[0])]", "Days off are in [\(calendars[1])]",
                "plus [no days] from [\(calendars[2])]",
            ]
        )
        #expect(page?.introduction == "Found in your calendars. Choose a word to change it.")
    }

    @Test(arguments: [["Training"], ["Workouts", "Work and vacation"]])
    mutating func `[SR-81baf2dad1e5/AK-fz7t] [SR-81baf2dad1e5/AK-ry7v] other names do not`(
        calendars: [String]
    ) {
        scenario.calendars = calendars
        #expect(
            sentences.prefix(3) == [
                "Work is in [no calendar]", "Days off are in [no calendar]",
                "plus holidays from [no calendar]",
            ]
        )
        #expect(page?.introduction == "Choose your calendars.")
    }

    @Test
    mutating func `[SR-12ff0158f242/AK-rc6q] only a tap confirms the suggestions`() throws {
        scenario.calendars = ["Work", "Vacation"]
        #expect(sentences.first == "Work is in [Work]")
        #expect(scenario.chosen(for: .work).isEmpty)
        try confirm()
        #expect(scenario.chosen(for: .work) == ["Work"])
        #expect(scenario.chosen(for: .vacation) == ["Vacation"])
        #expect(page?.introduction == nil && figures?.settings.text == "Done")
    }

    @Test
    mutating func `[SR-12ff0158f242/AK-dphn] another calendar can take the place`() throws {
        scenario.calendars = ["Work", "Office"]
        try answer("Office", for: .work)
        #expect(sentences.first == "Work is in [Office and Work]")
        try answer("Work", for: .work)
        #expect(sentences.first == "Work is in [Office]")
        #expect(scenario.settings == SettingsDocument())
        try confirm()
        #expect(scenario.chosen(for: .work) == ["Office"])
        #expect(scenario.settings.assignedCalendars.count == 1)
    }

    @Test
    mutating func `[SR-295d8f228e62/AK-d8r0] commutes follow from the work calendar`() throws {
        scenario.calendars = ["Office", "Training"]
        scenario.add("Office commute", on: monday, at(7)..<at(8))
        scenario.add("Project work", on: monday, at(8)..<at(12))
        scenario.add("Train the dog", on: monday, at(18)..<at(19), in: "Training")
        let sentence = "On site when I see [Office commute]"
        #expect(!sentences.contains(sentence))
        try answer("Office", for: .work)
        #expect(sentences.contains(sentence))
    }

    @Test
    mutating func `[SR-12ff0158f242/AK-k5qt] a suggested commute counts once confirmed`() throws {
        scenario.calendars = ["Work"]
        scenario.add("Office commute", on: monday, at(7)..<at(8), in: "Work")
        #expect(scenario.titles(for: .commute, .chosen).isEmpty)
        try confirm()
        #expect(scenario.titles(for: .commute, .chosen) == ["Office commute"])
    }

    @Test
    mutating func `[SR-12ff0158f242/AK-yr9d] nothing counts when the settings are left`() {
        scenario.calendars = ["Work"]
        scenario.add("Office commute", on: monday, at(7)..<at(8), in: "Work")
        #expect(sentences.contains("On site when I see [Office commute]"))
        #expect(figures?.month.rate.percent == .known("100\u{202F}%"))
        let left = scenario.home(after: [Self.settings, .back]).figures
        #expect(left?.week.note == .cause(CauseText(.noWorkCalendar)))
        #expect(scenario.settings.titles(in: .commute).isEmpty)
    }

    @Test
    mutating func `a suggested commute can be refused`() throws {
        scenario.calendars = ["Work"]
        scenario.add("Train", on: monday, at(7)..<at(8), in: "Work")
        #expect(sentences.contains("On site when I see [Train]"))
        guard case .titles(let page) = choices(for: .titles(.commute)) else { return }
        scenario.answers.append(try #require(page.choices.content?.first).change)
        #expect(sentences.contains("On site when I see [choose a title]"))
        try confirm()
        #expect(scenario.settings.titles(in: .commute).isEmpty)
    }

    @Test
    mutating func `suggestions come back when every role is gone`() {
        scenario.calendars = ["Work"]
        scenario.assign(.work, to: "Work")
        #expect(page?.introduction == nil)
        scenario.assign(nil, to: "Work")
        #expect(page?.introduction != nil && sentences.first == "Work is in [Work]")
    }

    @Test
    mutating func `nothing is suggested before the calendars are known`() {
        scenario.calendars = ["Work"]
        let screen = Screen.on(scenario.today)
        var open = screen
        open.take(Self.settings, at: start)
        let isProposal = { [document = scenario.settings] (screen: Screen, facts: Facts) in
            ShownSettings(document, isStored: true, answers: [], on: screen, facts).isProposal
        }
        #expect(isProposal(open, scenario.facts) && !isProposal(screen, scenario.facts))
        #expect(!isProposal(open, Facts(nil, at: scenario.moment)))
        scenario.access = .undecided
        #expect(!isProposal(open, scenario.facts))
    }
}
