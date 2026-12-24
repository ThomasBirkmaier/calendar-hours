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

    private var notices: [Notice] {
        Notice.all(scenario.settings, scenario.facts, isStored: true)
    }

    @Test
    func `[SR-156a9dad08c5/AK-j88j] it asks which holidays are days off`() {
        #expect(notices == [.holidaysOpen])
        let notice = Notice.holidaysOpen
        #expect(notice.text == "Which holidays are days off?" && notice.button == "Choose")
        #expect(notice.step == .tap(.settings(.titles(.holidays))))
    }

    @Test
    mutating func `[SR-156a9dad08c5/AK-hq4w] one selected holiday is an answer`() {
        scenario.select("Good Friday", in: .holidays)
        #expect(notices.isEmpty)
    }

    @Test
    mutating func `without a holiday calendar on the device there is nothing to ask`() {
        scenario.removeCalendar(Scenario.holidays)
        #expect(notices.isEmpty)
        scenario.assign(nil, to: Scenario.holidays)
        #expect(notices.isEmpty)
    }

    @Test
    mutating func `[SR-cd6dacd5b31c/AK-ztmt] it tells that an update is needed`() throws {
        scenario.select("Good Friday", in: .holidays)
        let other = try SettingsDocument(stored: Data(Self.later.utf8))
        scenario.settings = scenario.settings.merged(with: other)
        #expect(notices == [.updateNeeded])
        let notice = Notice.updateNeeded
        #expect(notice.text == "Update the app. A newer version has changed a setting.")
        #expect(notice.button == nil && notice.step == nil)
    }

    @Test
    func `a change that is not stored is told first`() {
        let all = Notice.all(scenario.settings, scenario.facts, isStored: false)
        #expect(all == [.notStored, .holidaysOpen])
        #expect(Notice.notStored.text == "The last change could not be saved.")
        #expect(Notice.notStored.button == nil)
    }

    @Test
    func `before the first reading only the settings speak`() {
        let facts = Facts(nil, at: scenario.moment)
        #expect(Notice.all(scenario.settings, facts, isStored: true).isEmpty)
    }
}
