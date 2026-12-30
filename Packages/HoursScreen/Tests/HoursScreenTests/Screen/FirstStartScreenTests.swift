import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// When the settings open on their own.
struct FirstStartScreenTests {
    private var scenario = Scenario()

    init() {
        scenario.settings = SettingsDocument()
        scenario.calendars = ["Work"]
    }

    /// Tells a screen everything that is known.
    private func tell(_ screen: inout Screen) {
        screen.openSettingsAtFirstStart(scenario.settings, scenario.facts, at: start)
    }

    @Test
    mutating func `[SR-8a9bc32dd819/AK-n41d] the suggestions come as soon as the access is there`()
    {
        var screen = Screen.on(scenario.today)
        scenario.access = .undecided
        tell(&screen)
        #expect(screen.place.open == nil)
        scenario.access = .granted
        tell(&screen)
        let page = scenario.home(on: screen, at: screen.restsFrom(at: start)).settings
        #expect(page?.sentences.first?.written == "Work is in [Work]")
    }

    @Test
    func `[SR-c4042eaec089/AK-gp30] [SR-c4042eaec089/AK-ty29] who closes them is asked next day`() {
        var screen = Screen.on(scenario.today)
        tell(&screen)
        screen.take(.back, at: start)
        tell(&screen)
        #expect(screen.place.open == nil)
        screen.comeBack(on: scenario.today, at: start)
        tell(&screen)
        #expect(screen.place.open == nil)
        screen.comeBack(on: scenario.today.advanced(by: 1), at: start)
        tell(&screen)
        #expect(screen.place.open == .settings(nil))
    }

    @Test
    mutating func `[SR-c4042eaec089/AK-yj1x] they stay closed when a calendar has or had a role`() {
        var screen = Screen.on(scenario.today)
        scenario.assign(.work, to: "Work")
        tell(&screen)
        scenario.assign(nil, to: "Work")
        tell(&screen)
        #expect(screen.place.open == nil)
    }

    @Test
    mutating func `[SR-81baf2dad1e5/AK-gj3v] who has taken the last role away is not asked anew`() {
        scenario.calendars = ["Work", "Vacation"]
        scenario.assign(.vacation, to: "Vacation")
        scenario.assign(nil, to: "Vacation")
        var screen = Screen.on(scenario.today)
        tell(&screen)
        #expect(screen.place.open == nil && screen.place.unit == .week)
        let home = scenario.home(on: screen, at: screen.restsFrom(at: start))
        #expect(home.settings == nil)
        #expect(home.figures?.week.note == .cause(CauseText(.noWorkCalendar)))
    }

    @Test
    func `they do not take the place of what is open`() {
        var screen = Screen.on(scenario.today)
        screen.take(.tap(.settings(.calendars(.work))), at: start)
        tell(&screen)
        #expect(screen.place.open == .settings(.calendars(.work)))
    }
}
