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
                "plus [0 days] from [\(calendars[2])]",
            ]
        )
        #expect(page?.introduction == "Found in your calendars. Please check.")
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
        #expect(sentences.first == "Work is in [Work and Office]")
        try answer("Work", for: .work)
        #expect(sentences.first == "Work is in [Office]")
        #expect(scenario.settings == SettingsDocument())
        try confirm()
        #expect(scenario.chosen(for: .work) == ["Office"])
        #expect(scenario.settings.assignedCalendars.count == 1)
    }

    @Test
    mutating func `[SR-81baf2dad1e5/AK-c1ng] a name can speak for commutes`() throws {
        scenario.calendars = ["Commute", "Arbeitsweg", "Work commute"]
        #expect(sentences.contains("Commutes are in [Commute and Arbeitsweg]"))
        #expect(sentences.first == "Work is in [no calendar]")
        #expect(scenario.settings.daysOnSite == nil)
        try confirm()
        #expect(scenario.chosen(for: .commute) == ["Arbeitsweg", "Commute"])
    }

    @Test
    mutating func `[SR-8ac6055709a2/AK-h8yk] [SR-8ac6055709a2/AK-s9vm] only a confirmation counts`()
    {
        scenario.calendars = ["Work", "Commute"]
        scenario.addCommute(on: monday)
        #expect(home.figures?.month.onSite?.rate.percent == .known("100%"))
        var closed = screen
        closed.take(.back, at: start)
        let left = scenario.home(on: closed, at: closed.restsFrom(at: start)).figures
        #expect(left?.week.note == .cause(CauseText(.noWorkCalendar)))
        #expect(left?.week.hours.text == "–")
        #expect(scenario.settings == SettingsDocument())
    }

    @Test
    mutating func `a suggested commute calendar can be refused`() throws {
        scenario.calendars = ["Work", "Commute"]
        #expect(sentences.contains("Commutes are in [Commute]"))
        try answer("Commute", for: .commute)
        #expect(sentences.contains("Days on site are [not counted]"))
        try confirm()
        #expect(scenario.settings.daysOnSite == nil && scenario.chosen(for: .work) == ["Work"])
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
        #expect(!isProposal(open, scenario.unread))
        scenario.access = .undecided
        #expect(!isProposal(open, scenario.facts))
    }
}
