import HoursCore
import Testing

@testable import HoursScreen

/// What the app suggests at the first start and what comes of it.
struct FirstRunPageTests {
    private var scenario = Scenario()
    /// What the person has changed before the confirmation.
    private var answers: [SettingsChange] = []
    private let monday = Day(12, 10, 2_026)

    private var page: FirstRunPage? {
        FirstRunPage(answers, scenario.settings, scenario.facts, .british)
    }
    /// The sentences on the page, or none without the page.
    private var sentences: [String] { page?.sentences.map(\.written) ?? [] }

    init() {
        scenario.settings = SettingsDocument()
        scenario.calendars = []
    }

    /// Taps a calendar on the page that asks for a role.
    private mutating func answer(_ calendar: String, for role: CalendarRole) throws {
        let proposal = try #require(page).proposal
        let choices = CalendarsPage(for: role, proposal, scenario.facts, .british).choices
        let choice = choices.content?.first { $0.title == calendar }
        answers.append(try #require(choice).change)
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
        #expect(page?.introduction == "Found in your calendars. Tap to change.")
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
        #expect(page?.introduction == "Tap to choose your calendars.")
    }

    @Test
    mutating func `[SR-12ff0158f242/AK-rc6q] only a tap confirms the suggestions`() throws {
        scenario.calendars = ["Work", "Vacation"]
        let start = try #require(page).start
        #expect(start.title == "Start" && scenario.settings.assignedCalendars.isEmpty)
        #expect(scenario.chosen(for: .work).isEmpty)
        try scenario.apply(start.change)
        #expect(scenario.chosen(for: .work) == ["Work"])
        #expect(scenario.chosen(for: .vacation) == ["Vacation"])
        #expect(page == nil)
    }

    @Test
    mutating func `[SR-12ff0158f242/AK-dphn] another calendar can take the place`() throws {
        scenario.calendars = ["Work", "Office"]
        try answer("Office", for: .work)
        #expect(sentences.first == "Work is in [Office and Work]")
        try answer("Work", for: .work)
        #expect(sentences.first == "Work is in [Office]")
        #expect(scenario.settings == SettingsDocument())
        try scenario.apply(page?.start.change)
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
        #expect(scenario.titles(for: .commute, .chosen).isEmpty)
        try scenario.apply(page?.start.change)
        #expect(scenario.titles(for: .commute, .chosen) == ["Office commute"])
    }

    @Test
    mutating func `a suggested commute can be refused`() throws {
        scenario.calendars = ["Work"]
        scenario.add("Train", on: monday, at(7)..<at(8), in: "Work")
        let proposal = try #require(page).proposal
        #expect(proposal.titles(in: .commute) == [EventTitle("Train")])
        let choices = TitlesPage(for: .commute, proposal, scenario.facts, .british).choices
        answers.append(try #require(choices.content?.first).change)
        #expect(page?.proposal.titles(in: .commute).isEmpty == true)
        try scenario.apply(page?.start.change)
        #expect(scenario.settings.titles(in: .commute).isEmpty)
    }

    @Test
    mutating func `suggestions come back when every role is gone`() throws {
        scenario.calendars = ["Work"]
        scenario.assign(.work, to: "Work")
        #expect(page == nil)
        scenario.assign(nil, to: "Work")
        #expect(sentences.first == "Work is in [Work]")
        try scenario.apply(page?.start.change)
        #expect(scenario.chosen(for: .work) == ["Work"])
    }

    @Test
    mutating func `nothing is suggested before the calendars are known`() {
        scenario.calendars = ["Work"]
        scenario.access = .undecided
        #expect(page == nil)
        scenario.access = .granted
        #expect(page != nil)
        let waiting = Facts(nil, at: scenario.moment)
        #expect(FirstRunPage([], scenario.settings, waiting, .british) == nil)
    }
}
