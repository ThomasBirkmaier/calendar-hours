import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// What the app says although the figures are there.
struct NoticeTests {
    /// Settings with a choice that only a later version of the app knows.
    private static let later = #"""
        {"choices":[{"choice":{"changed":1000,"value":"blue"},"key":{"kind":"color","names":[]}}]}
        """#

    private let christmas = Day(25, 12, 2_026)

    private var scenario = Scenario()

    init() {
        scenario.addAllDay("Christmas Day", on: christmas...christmas, in: Scenario.holidays)
    }

    /// Returns the notices on the home screen once the person has done some steps.
    private func notices(after steps: Step...) throws -> [Notice] {
        try #require(scenario.home(after: steps).figures).notices
    }

    @Test
    func `[SR-156a9dad08c5/AK-j88j] it asks which holidays are days off`() throws {
        #expect(try notices() == [.holidaysOpen])
        let words = Notice.holidaysOpen.words
        #expect(words.text == "Which holidays are off?")
        #expect(words.tap == .step(.tap(.settings(.titles(.holidays)))))
    }

    @Test
    mutating func `[SR-156a9dad08c5/AK-hq4w] one selected holiday is an answer`() throws {
        let friday = Day(3, 4, 2_026)
        scenario.addAllDay("Good Friday", on: friday...friday, in: Scenario.holidays)
        scenario.select("Good Friday", in: .holidays)
        #expect(try notices().isEmpty)
    }

    @Test
    mutating func `[SR-156a9dad08c5/AK-r427] a title that no holiday has is no answer`() throws {
        scenario.events.removeAll()
        scenario.addAllDay("Weihnachten", on: christmas...christmas, in: Scenario.holidays)
        scenario.select("Christmas Day", in: .holidays)
        #expect(try notices() == [.holidaysOpen])
    }

    @Test
    mutating func `[SR-156a9dad08c5/AK-d4fp] a missing holiday calendar is no question`() throws {
        scenario.calendars.append("Bank holidays")
        scenario.assign(.holidays, to: "Bank holidays")
        scenario.removeCalendar("Bank holidays")
        // The ticks can belong to it, so the holidays of the other one ask for nothing.
        #expect(try notices().isEmpty)
        scenario.removeCalendar(Scenario.holidays)
        #expect(try notices().isEmpty)
    }

    @Test
    mutating func `without holidays there is nothing to ask`() throws {
        var chosenNone = self
        chosenNone.scenario.assign(nil, to: Scenario.holidays)
        #expect(try chosenNone.notices().isEmpty)
        scenario.events.removeAll()
        #expect(try notices().isEmpty)
    }

    @Test
    mutating func `[SR-cd6dacd5b31c/AK-ztmt] it tells that an update is needed`() throws {
        scenario.select("Christmas Day", in: .holidays)
        try receiveLaterSettings()
        #expect(try notices() == [.updateNeeded])
        #expect(Notice.updateNeeded.words == TapText("App update needed", nil))
        for step in [Step.tap(.settings(nil)), .tap(.settings(.goal)), .rules, .tap(.hours(.year))]
        {
            #expect(try notices(after: step) == [.updateNeeded])
        }
        scenario.access = .denied
        #expect(scenario.home(after: []).noAccess?.notices == [.updateNeeded])
    }

    @Test
    mutating func `no notice hides another one, a cause or a day off`() throws {
        try receiveLaterSettings()
        scenario.memory.isStored = false
        scenario.addAllDay("Hiking", on: scenario.today...scenario.today)
        #expect(try notices() == [.notStored, .updateNeeded, .holidaysOpen])
        #expect(try Set(notices().map(\.id)).count == 3)
        #expect(Notice.notStored.words == TapText("Last change not saved", nil))
        #expect(scenario.home(after: []).figures?.week.daysOff.count == 1)
        scenario.removeCalendar(Scenario.vacation)
        #expect(try notices().contains(.updateNeeded))
        #expect(CauseText(try #require(scenario.facts.cause)).title == "Vacation calendar missing")
    }

    @Test
    func `in another week the way back to today has their place`() throws {
        let page = try #require(scenario.home(after: [.move(1)]).figures)
        #expect(page.today != nil && page.notices.isEmpty)
        #expect(try notices(after: .move(1), .today) == [.holidaysOpen])
    }

    @Test
    mutating func `before the first reading only the settings speak`() {
        let facts = scenario.unread
        #expect(Notice.all(scenario.shown, facts, isAsked: false).isEmpty)
        scenario.memory.isStored = false
        #expect(Notice.all(scenario.shown, facts, isAsked: false) == [.notStored])
    }

    @Test
    mutating func `the settings ask for the holidays themselves`() throws {
        #expect(try notices(after: .tap(.settings(nil))).isEmpty)
        scenario.memory.isStored = false
        #expect(try notices(after: .tap(.settings(nil))) == [.notStored])
    }

    @Test
    func `beside the settings it gives way only while they ask for the holidays`() {
        let holidays = Step.tap(.settings(.titles(.holidays)))
        let notices = { (steps: [Step]) in
            let screen = scenario.screen(in: .window(1_120), after: steps)
            return scenario.home(on: screen, at: screen.restsFrom(at: start)).figures?.notices
        }
        #expect(notices([]) == [.holidaysOpen])
        #expect(notices([.tap(.settings(nil))]) == [.holidaysOpen])
        #expect(notices([.tap(.settings(.goal))]) == [.holidaysOpen])
        #expect(notices([holidays])?.isEmpty == true)
        #expect(notices([holidays, holidays]) == [.holidaysOpen])
    }

    /// Lets the settings of a later version come from another device.
    private mutating func receiveLaterSettings() throws {
        let other = try SettingsDocument(stored: Data(Self.later.utf8))
        scenario.settings = scenario.settings.merged(with: other)
    }
}
