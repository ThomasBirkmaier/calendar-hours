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

    /// Returns the days of the week and the places of their texts now.
    func drawing() throws -> WeekDrawing {
        session.week(at: clock.now, try figures().week.note)
    }

    /// Returns where a finger opens something now.
    func boxes() throws -> [HomeMeasures.FigureBox] {
        measures.boxes(of: try figures(), try drawing().rows)
    }

    /// Returns where VoiceOver stops now.
    func stops() throws -> [HomeMeasures.VoiceStop] {
        measures.stops(of: try figures(), try drawing().rows)
    }

    /// Does what a person asks for and waits until everything rests.
    func finish(_ step: Step) {
        session.take(step)
        rest()
    }
}
