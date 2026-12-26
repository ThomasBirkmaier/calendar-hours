import HoursCore
import Testing

@testable import HoursScreen

/// What “Start” does at the first start as long as nobody has said which holidays are off.
struct StartWithHolidaysTests {
    /// An iPhone, and a window on a Mac, where the settings stand beside the figures.
    private static let rooms = [Screen.on().room, .window(1_120)]

    private var scenario = Scenario()
    private var screen = Screen.on()

    private var figures: HomeFigures? {
        scenario.home(on: screen, at: screen.restsFrom(at: start)).figures
    }
    private var page: SettingsPage? {
        guard case .settings(let page) = figures?.opened else { return figures?.settingsBeside }
        return page
    }
    /// The titles of the holidays while the settings ask for them.
    private var holidays: TitlesPage? {
        if case .titles(let page) = page?.question { page } else { nil }
    }
    private var button: TapText? { figures?.settings }
    /// Whether nothing is set.
    private var isUntouched: Bool { scenario.settings == SettingsDocument() }

    init() {
        let christmas = Day(25, 12, 2_026)
        scenario.settings = SettingsDocument()
        scenario.calendars = ["Work", "US Holidays"]
        scenario.addAllDay("Christmas Day", on: christmas...christmas, in: "US Holidays")
    }

    /// Starts the app, which opens the settings by itself.
    private mutating func launch(in room: Room) {
        screen.adapt(to: room, at: start)
        screen.openSettingsAtFirstStart(scenario.settings, scenario.facts, at: start)
    }

    /// Taps “Start”.
    private mutating func tapStart() throws {
        let words = try #require(button)
        #expect(words.text == "Start")
        if let step = words.step {
            screen.take(step, at: start)
        } else {
            try scenario.apply(words.change)
            scenario.memory.forgetAnswers()
            screen.take(.tap(.settings(nil)), at: start)
        }
    }

    /// Taps the word before the holidays, which opens or closes their titles.
    private mutating func tapDays() throws {
        let word = try #require(page?.sentences[2].words.first)
        screen.take(word.step, at: start)
    }

    /// Taps a choice, which is only an answer.
    private mutating func answer(_ change: SettingsChange?) throws {
        let shown = scenario.shown(on: screen, at: start)
        scenario.memory.keep(try #require(change), in: shown, at: start)
    }

    @Test(arguments: rooms)
    mutating func `[SR-156a9dad08c5/AK-nxhw] “Start” asks for the holidays first`(room: Room) throws
    {
        launch(in: room)
        #expect(page?.sentences[2].written == "plus [which days?] from [US Holidays]")
        #expect(button?.spoken == "Start, asks which holidays are off")
        try tapStart()
        #expect(holidays != nil && page?.introduction != nil)
        #expect(isUntouched && figures?.notices.isEmpty == true)
        #expect(button?.text == "Start" && button?.spoken == "Start")
    }

    @Test(arguments: rooms, [false, true])
    mutating func `[SR-156a9dad08c5/AK-vmqf] while it asks “Start” starts, ticked or not`(
        room: Room,
        isTicked: Bool,
    ) throws {
        launch(in: room)
        try tapDays()
        if isTicked { try answer(holidays?.choices.content?.first?.change) }
        #expect(button?.spoken == "Start")
        try tapStart()
        #expect(scenario.chosen(for: .work) == ["Work"])
        #expect(scenario.chosen(for: .holidays) == ["US Holidays"])
        #expect(scenario.chosenTitles(for: .holidays) == (isTicked ? ["Christmas Day"] : []))
        #expect(page == nil && figures?.week.name.title == "This week")
        #expect(figures?.notices == (isTicked ? [] : [.holidaysOpen]))
    }

    @Test(arguments: rooms)
    mutating func `[SR-156a9dad08c5/AK-k1j9] without a calendar for work it starts at once`(
        room: Room
    ) throws {
        scenario.removeCalendar("Work")
        launch(in: room)
        #expect(button?.spoken == "Start")
        try tapStart()
        #expect(page == nil && scenario.chosen(for: .holidays) == ["US Holidays"])
        #expect(figures?.week.note == .cause(CauseText(.noWorkCalendar)))
    }

    @Test(arguments: rooms)
    mutating func `titles that are closed without a tick open again, and with one it starts`(
        room: Room
    ) throws {
        launch(in: room)
        try tapStart()
        try tapDays()
        #expect(holidays == nil && button?.spoken == "Start, asks which holidays are off")
        try tapStart()
        try answer(holidays?.choices.content?.first?.change)
        try tapDays()
        #expect(holidays == nil && isUntouched && button?.spoken == "Start")
        try tapStart()
        #expect(page == nil && scenario.chosenTitles(for: .holidays) == ["Christmas Day"])
    }

    @Test(arguments: rooms)
    mutating func `another open question gives way to the holidays`(room: Room) throws {
        launch(in: room)
        screen.take(.tap(.settings(.calendars(.vacation))), at: start)
        #expect(page?.question != nil && holidays == nil)
        try tapStart()
        #expect(holidays != nil && isUntouched)
    }

    @Test(arguments: rooms)
    mutating func `a calendar that is chosen for work lets it ask as well`(room: Room) throws {
        scenario.calendars = ["Projects", "US Holidays"]
        launch(in: room)
        #expect(button?.spoken == "Start")
        screen.take(.tap(.settings(.calendars(.work))), at: start)
        guard case .calendars(let calendars) = page?.question else {
            Issue.record("The question for the work calendar is not open.")
            return
        }
        try answer(calendars.choices.content?.first { $0.name == "Projects" }?.change)
        try tapStart()
        #expect(holidays != nil && isUntouched)
    }

    @Test(arguments: rooms)
    mutating func `settings of another device leave the holidays open`(room: Room) throws {
        launch(in: room)
        try tapStart()
        scenario.assign(.work, to: "Work")
        scenario.assign(.holidays, to: "US Holidays")
        #expect(holidays != nil && page?.introduction == nil && button?.text == "Done")
    }
}
