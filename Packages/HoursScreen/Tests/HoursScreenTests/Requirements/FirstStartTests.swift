import HoursCore
import Testing

@testable import HoursScreen

/// What the app suggests at the first start and what comes of it.
struct FirstStartTests {
    private static let settings = Step.tap(.settings(nil))

    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)

    /// The screen of an app that has been started and has read the calendars.
    private var screen: Screen {
        var started = Screen.on(scenario.today)
        started.openSettingsAtFirstStart(scenario.settings, scenario.facts, at: start)
        return started
    }
    /// The home screen after the start, without any tap.
    private var home: HomePage { scenario.home(on: screen, at: screen.restsFrom(at: start)) }
    private var page: SettingsPage? { home.settings }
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
        keep(try #require(choice).change)
    }

    /// Hands an answer over, which the app only remembers.
    private mutating func keep(_ answer: SettingsChange) {
        scenario.memory.keep(answer, in: scenario.shown(on: screen, at: start), at: start)
    }

    /// Taps “Start”.
    private mutating func confirm() throws {
        let button = try #require(home.figures).settings
        #expect(button.text == "Start")
        try scenario.apply(button.change)
        scenario.memory.forgetAnswers()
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
        #expect(home.figures?.opened == nil)
        let open = scenario.home(after: [Self.settings])
        #expect(open.settings?.introduction == nil && open.figures?.settings.text == "Done")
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
        #expect(home.figures?.month.rate.percent == .known("100\u{202F}%"))
        var closed = screen
        closed.take(.back, at: start)
        let left = scenario.home(on: closed, at: closed.restsFrom(at: start)).figures
        #expect(left?.week.note == .cause(CauseText(.noWorkCalendar)))
        #expect(scenario.settings.titles(in: .commute).isEmpty)
    }

    @Test
    mutating func `a suggested commute can be refused`() throws {
        scenario.calendars = ["Work"]
        scenario.add("Train", on: monday, at(7)..<at(8), in: "Work")
        #expect(sentences.contains("On site when I see [Train]"))
        guard case .titles(let page) = choices(for: .titles(.commute)) else { return }
        keep(try #require(page.choices.content?.first).change)
        #expect(sentences.contains("On site when I see [choose a title]"))
        try confirm()
        #expect(scenario.settings.titles(in: .commute).isEmpty)
    }

    @Test
    mutating func `suggestions come back when every role is gone`() {
        scenario.calendars = ["Work"]
        scenario.assign(.work, to: "Work")
        #expect(scenario.home(after: [Self.settings]).settings?.introduction == nil)
        scenario.assign(nil, to: "Work")
        #expect(page?.introduction != nil && sentences.first == "Work is in [Work]")
    }

    @Test
    mutating func `nothing is suggested before the calendars are known`() {
        scenario.calendars = ["Work"]
        let closed = Screen.on(scenario.today)
        var open = closed
        open.take(Self.settings, at: start)
        let isProposal = { [document = scenario.settings] (screen: Screen, facts: Facts) in
            ShownSettings(document, SettingsMemory(), on: screen, facts, at: start).isProposal
        }
        #expect(isProposal(open, scenario.facts) && !isProposal(closed, scenario.facts))
        #expect(!isProposal(open, Facts(nil, at: scenario.moment)))
        scenario.access = .undecided
        #expect(!isProposal(open, scenario.facts))
    }
}
