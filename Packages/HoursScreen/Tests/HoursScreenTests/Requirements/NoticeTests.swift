import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// What the home screen says although the figures are there.
struct NoticeTests {
    /// Settings with a choice that only a later version of the app knows.
    private static let later = #"""
        {"choices":[{"choice":{"changed":1000,"value":"blue"},"key":{"kind":"color","names":[]}}]}
        """#

    private var scenario = Scenario()

    /// Returns the notices of the week view.
    private func notices() throws -> [Notice] {
        try #require(scenario.home(after: []).figures).notices
    }

    @Test
    func `[SR-156a9dad08c5/AK-j88j] it asks which holidays are days off`() throws {
        #expect(try notices() == [.holidaysOpen])
        let notice = Notice.holidaysOpen
        #expect(notice.text == "Which holidays are days off?" && notice.button?.text == "Choose")
        #expect(notice.button?.step == .tap(.settings(.titles(.holidays))))
    }

    @Test
    mutating func `[SR-156a9dad08c5/AK-hq4w] one selected holiday is an answer`() throws {
        scenario.select("Good Friday", in: .holidays)
        #expect(try notices().isEmpty)
    }

    @Test
    mutating func `without a holiday calendar on the device there is nothing to ask`() throws {
        scenario.removeCalendar(Scenario.holidays)
        #expect(try notices().isEmpty)
        scenario.assign(nil, to: Scenario.holidays)
        #expect(try notices().isEmpty)
    }

    @Test
    mutating func `[SR-cd6dacd5b31c/AK-ztmt] it tells that an update is needed`() throws {
        scenario.select("Good Friday", in: .holidays)
        let other = try SettingsDocument(stored: Data(Self.later.utf8))
        scenario.settings = scenario.settings.merged(with: other)
        #expect(try notices() == [.updateNeeded])
        let notice = Notice.updateNeeded
        #expect(
            notice.text
                == "Update the app. A newer version on another device has changed a setting."
        )
        #expect(notice.button == nil)
        for step in [Step.tap(.settings(nil)), .tap(.settings(.goal)), .rules] {
            #expect(scenario.home(after: [step]).figures?.notices == [.updateNeeded])
        }
        scenario.access = .denied
        #expect(scenario.home(after: []).noAccess?.notices == [.updateNeeded])
    }

    @Test
    mutating func `a change that is not stored is told first`() throws {
        scenario.memory.isStored = false
        #expect(try notices() == [.notStored, .holidaysOpen])
        #expect(try Set(notices().map(\.id)).count == 2)
        #expect(Notice.notStored.text == "The last change could not be saved.")
        #expect(Notice.notStored.button == nil)
    }

    @Test
    func `before the first reading only the settings speak`() {
        let facts = Facts(nil, at: scenario.moment)
        #expect(Notice.all(scenario.shown, .nothing, facts).isEmpty)
    }

    @Test
    mutating func `the settings ask for the holidays themselves`() {
        scenario.memory.isStored = false
        #expect(scenario.home(after: [.tap(.settings(nil))]).figures?.notices == [.notStored])
        #expect(scenario.home(after: [.rules]).figures?.notices.count == 2)
    }
}
