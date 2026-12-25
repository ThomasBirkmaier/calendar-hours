import Foundation
import HoursCore

@testable import HoursScreen

extension Scenario {
    /// Returns the screen of a window with a width once the person has done some steps.
    func window(_ width: Double = 1_120, after steps: [Step?] = []) -> Screen {
        var screen = Screen.on(today, settings)
        screen.adapt(to: .window(width), at: start)
        for step in steps.compactMap(\.self) { screen.take(step, at: start) }
        return screen
    }

    /// Returns what such a window says when everything rests.
    func figures(in width: Double = 1_120, after steps: [Step?] = []) -> HomeFigures? {
        let screen = window(width, after: steps)
        return home(on: screen, at: max(screen.restsFrom(at: start), start)).figures
    }
}
