import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// What a window says while the settings stand in a window of their own beside it.
struct SettingsBesideFiguresTests {
    private static let settings = Step.tap(.settings(nil))

    private var scenario = Scenario()

    init() throws {
        try scenario.setTarget(40)
        scenario.addOrdinaryDays(Period(.week, containing: scenario.today).days)
    }

    @Test(arguments: [440, 756, 1_120])
    func `[SR-8cd854aef6d3/AK-xs2v] nothing in the first window changes`(width: Double) throws {
        let before = try #require(scenario.figures(in: width))
        let page = try #require(scenario.figures(in: width, after: [Self.settings]))
        #expect(before.settingsBeside == nil && page.settingsBeside == scenario.settingsPage)
        #expect(page.week == before.week && page.month == before.month && page.year == before.year)
        #expect(page.others == before.others && page.notices == before.notices)
        #expect(page.opened == nil && page.settings.text == "Done")
        #expect(scenario.figures(in: width, after: [Self.settings, page.settings.step]) == before)
    }

    @Test
    func `one of their questions opens there, and on an iPhone they stand above the figures`() {
        let steps = [Self.settings, .tap(.settings(.goal))]
        guard case .goal = scenario.figures(after: steps)?.settingsBeside?.question else {
            Issue.record("The question for the goal is not open.")
            return
        }
        let page = scenario.home(after: steps).figures
        #expect(page?.settingsBeside == nil && page?.opened != nil)
    }

    @Test
    func `at the first start they say what has been found and end with Start`() throws {
        var first = Scenario()
        first.settings = SettingsDocument()
        first.calendars = ["Work"]
        var screen = Screen.on(first.today, first.settings)
        screen.adapt(to: .window(1_120), at: start)
        screen.openSettingsAtFirstStart(first.settings, first.facts, at: start)
        let page = try #require(first.home(on: screen, at: start).figures)
        #expect(page.settingsBeside?.introduction?.hasPrefix("Found in your calendars") == true)
        #expect(page.settings.text == "Start" && page.settings.change != nil)
    }

    @Test(arguments: [0, -1])
    func `the week that a change shows is not read, so the toolbar keeps what it has`(
        weeks: Int
    ) throws {
        var screen = scenario.window(after: [Self.settings, .move(weeks)])
        let rest = max(screen.restsFrom(at: start), start)
        let before = try #require(scenario.home(on: screen, at: rest).figures)
        let change = TargetChange(target: .hours(30), month: Month(3, of: 2_026))
        screen.show(.target(change), in: scenario.settings, scenario.facts, at: rest)
        let there = try #require(scenario.home(on: screen, at: rest + 1).figures)
        #expect(there.month.name.title == "March")
        #expect(there.today == before.today && there.notices == before.notices)
        // A hand that takes the strip reads the week, so the way back comes.
        screen.scroll(.touched(0), at: rest + 1)
        let read = try #require(scenario.home(on: screen, at: rest + 1.1).figures)
        #expect(read.month.name.title == "March" && read.today != nil && read.notices.isEmpty)
    }
}
