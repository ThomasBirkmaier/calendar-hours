import HoursScreen
import Testing

@testable import HoursUI

extension TestSession {
    /// The places above the strip on a screen with one pixel in a point.
    var measures: HomeMeasures {
        HomeMeasures(of: session.screen, at: clock.now, text: 1, density: 1)
    }

    /// Returns what the home screen says now.
    func figures() throws -> HomeFigures {
        try #require(session.figures(at: clock.now))
    }

    /// Does what a person asks for and waits until everything rests.
    func finish(_ step: Step) {
        session.take(step)
        rest()
    }
}
