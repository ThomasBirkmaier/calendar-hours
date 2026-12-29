import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The settings stand in the window with the views on a Mac, beside their numbers.
struct SettingsWindowTests {
    private static let settings = Step.tap(.settings(nil))

    private var scenario = Scenario()

    /// Returns a screen in a window after some steps.
    private func screen(after steps: [Step]) -> Screen {
        var screen = Screen.on(scenario.today)
        screen.adapt(to: .window(1_120), at: start)
        for step in steps { screen.take(step, at: start) }
        return screen
    }

    @Test(arguments: [440.0, 756, 1_120])
    mutating func `[SR-8cd854aef6d3/AK-xs2v] the window shows the same numbers beside them`(
        width: Double
    ) throws {
        try scenario.setTarget(40)
        scenario.addOrdinaryDays(Period(.week, containing: scenario.today).days)
        let before = try #require(scenario.figures(in: width))
        let page = try #require(scenario.figures(in: width, after: [Self.settings]))
        #expect(page.opened == .settings(scenario.settingsPage))
        #expect(page.settings.text == "Calendars and rules")
        for (old, new) in [
            (before.week.hours, page.week.hours), (before.month.hours, page.month.hours),
            (before.year.hours, page.year.hours),
        ] {
            #expect(new.actual == old.actual && new.target == old.target)
            #expect(new.actual.content != nil && new.target.content != nil)
        }
        #expect(scenario.figures(in: width, after: [Self.settings, page.settings.step]) == before)
    }

    @Test
    mutating func `[SR-8cd854aef6d3/AK-bg15] a new target counts while they are still open`() throws
    {
        scenario.today = Day(13, 1, 2_027)
        try scenario.setTarget(40)
        let screen = screen(after: [.tap(.settings(.targets))])
        let target = { (scenario: Scenario) in
            scenario.home(on: screen, at: start).figures?.week.hours.target
        }
        #expect(target(scenario) == .known("40"))
        try scenario.setTarget(32, from: Month(1, of: 2_027))
        #expect(target(scenario) == .known("32"))
        #expect(screen.place.open == .settings(.targets))
    }

    @Test
    func `[SR-8cd854aef6d3/AK-fktn] what is open is still open after them`() {
        let screen = screen(after: [.tap(.hours(.month)), Self.settings, Self.settings])
        #expect(screen.place.open == .hours(.month))
    }

    @Test(arguments: [440.0, 756, 1_120])
    mutating func `[SR-8cd854aef6d3/AK-m7qd] a click on a rate asks for its goal`(
        width: Double
    ) throws {
        try scenario.setTarget(40)
        scenario.setGoal(60)
        scenario.addOrdinaryDays(Period(.week, containing: scenario.today).days)
        let page = try #require(scenario.figures(in: width, after: [Self.settings]))
        let click = try #require(page.month.onSite?.rate.step)
        let asked = scenario.figures(in: width, after: [Self.settings, click])
        #expect(asked?.opened == .settings(scenario.settingsPage(asking: .goal)))
        #expect(scenario.figures(in: width, after: [Self.settings, click, click]) == page)
    }
}
