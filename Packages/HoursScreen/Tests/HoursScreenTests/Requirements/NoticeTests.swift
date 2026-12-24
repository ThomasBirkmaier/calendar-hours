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

    private var scenario = Scenario()

    /// Returns the notice in the week view of this week, or of the week that some steps lead to.
    private func notice(after steps: Step...) throws -> Notice? {
        let note = try #require(scenario.home(after: steps).figures).week.note
        return if case .notice(let notice) = note { notice } else { nil }
    }

    @Test
    func `[SR-156a9dad08c5/AK-j88j] it asks which holidays are days off`() throws {
        #expect(try notice() == .holidaysOpen)
        let notice = Notice.holidaysOpen
        #expect(notice.text == "Which holidays are days off?" && notice.button?.text == "Choose")
        #expect(notice.button?.step == .tap(.settings(.titles(.holidays))))
    }

    @Test
    mutating func `[SR-156a9dad08c5/AK-hq4w] one selected holiday is an answer`() throws {
        scenario.select("Good Friday", in: .holidays)
        #expect(try notice() == nil)
    }

    @Test
    mutating func `without a holiday calendar on the device there is nothing to ask`() throws {
        scenario.removeCalendar(Scenario.holidays)
        #expect(try notice() == nil)
        scenario.assign(nil, to: Scenario.holidays)
        #expect(try notice() == nil)
    }

    @Test
    mutating func `[SR-cd6dacd5b31c/AK-ztmt] it tells that an update is needed`() throws {
        scenario.select("Good Friday", in: .holidays)
        try receiveLaterSettings()
        #expect(try notice() == .updateNeeded && notice(after: .rules) == .updateNeeded)
        #expect(Notice.updateNeeded.text == "Update the app to use all settings.")
        #expect(Notice.updateNeeded.button == nil)
        for question in [nil, .goal] as [Place.Question?] {
            let home = scenario.home(after: [.tap(.settings(question))])
            #expect(home.settings?.notice == .updateNeeded)
        }
        scenario.access = .denied
        #expect(scenario.home(after: []).noAccess?.notice == .updateNeeded)
    }

    @Test
    mutating func `one notice is told at a time, what can be done at once before the update`()
        throws
    {
        try receiveLaterSettings()
        #expect(try notice() == .holidaysOpen)
        scenario.memory.isStored = false
        #expect(try notice() == .notStored)
        #expect(Notice.notStored.text == "The last change was not saved.")
        #expect(Notice.notStored.button == nil)
    }

    @Test
    mutating func `a notice goes before the days off, but only in the week of today`() throws {
        for day in [scenario.today, scenario.today.advanced(by: 7)] {
            scenario.addAllDay("Hiking", on: day...day)
        }
        #expect(try notice() == .holidaysOpen)
        #expect(try notice(after: .move(1)) == nil)
        #expect(scenario.home(after: [.move(1)]).figures?.week.daysOff.count == 1)
        #expect(try notice(after: .tap(.hours(.week))) == nil)
        scenario.removeCalendar(Scenario.vacation)
        #expect(try notice() == nil)
    }

    @Test
    mutating func `before the first reading only the settings speak`() {
        let facts = Facts(nil, at: scenario.moment)
        #expect(Notice.current(scenario.shown, facts, isInSettings: false) == nil)
        scenario.memory.isStored = false
        #expect(Notice.current(scenario.shown, facts, isInSettings: false) == .notStored)
    }

    @Test
    mutating func `the settings ask for the holidays themselves`() throws {
        let settings = Step.tap(.settings(nil))
        #expect(try #require(scenario.home(after: [settings]).settings).notice == nil)
        #expect(try notice(after: settings) == nil)
        scenario.memory.isStored = false
        #expect(scenario.home(after: [settings]).settings?.notice == .notStored)
    }

    /// Lets the settings of a later version come from another device.
    private mutating func receiveLaterSettings() throws {
        let other = try SettingsDocument(stored: Data(Self.later.utf8))
        scenario.settings = scenario.settings.merged(with: other)
    }
}
