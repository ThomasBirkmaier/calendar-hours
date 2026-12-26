import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The settings stand beside the figures on a Mac.
struct SettingsWindowTests {
    private var scenario = Scenario()

    /// Returns a screen in a window after some steps.
    private func screen(after steps: [Step]) -> Screen {
        var screen = Screen.on(scenario.today)
        screen.adapt(to: .window(1_120), at: start)
        for step in steps { screen.take(step, at: start) }
        return screen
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
        #expect(screen.place.beside == .settings(.targets))
    }

    @Test
    func `[SR-8cd854aef6d3/AK-fktn] what is open is still open after them`() {
        let screen = screen(after: [
            .tap(.hours(.month)), .tap(.settings(nil)), .tap(.settings(nil)),
        ])
        #expect(screen.place.open == .hours(.month) && screen.place.beside == nil)
    }
}
