import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// What ends the journey of the strip to the week that a changed setting changes.
struct VisitEndTests {
    private var journeys: Journeys

    init() throws { journeys = try Journeys() }

    @Test(arguments: [0.2, 1.0])
    mutating func `a change of no week shows all at once and sends the strip home`(after: Double) {
        journeys.change()
        journeys.screen.fit(journeys.picture(longest: 60), at: start + 0.1)
        let moment = start + after
        let seen = journeys.screen.pose(at: moment).withoutFigures
        journeys.change(.goal(nil), at: moment)
        let screen = journeys.screen
        #expect(screen.pose(at: moment).withoutFigures == seen)
        #expect(!screen.tellsOfLastFacts(at: moment) && screen.day(at: moment) == screen.today)
        #expect(journeys.days(from: moment, for: 3) == [screen.today])
        #expect(screen.pose(at: moment + 0.4).hours > 58)
        #expect(screen.pose(at: moment + 2) == Pose(at: screen.place, hours: 60))
    }

    @Test
    mutating func `a hand that has taken over keeps the strip through such a change`() {
        journeys.change()
        journeys.screen.scroll(.touched(0), at: start + 1)
        let held = journeys.screen
        journeys.change(.goal(nil), at: start + 2)
        #expect(journeys.screen == held)
        journeys.screen.scroll(.rested, at: start + 3)
        let left = journeys.screen
        journeys.change(.goal(nil), at: start + 3.5)
        #expect(journeys.screen == left)
    }

    @Test(arguments: [0.2, 1.0])
    mutating func `another day forgets it, and nothing of it is seen`(after: Double) {
        journeys.change()
        let tomorrow = journeys.screen.today.advanced(by: 1)
        journeys.screen.comeBack(on: tomorrow, at: start + after)
        let screen = journeys.screen
        #expect(journeys.days(from: start + after, for: 3) == [tomorrow])
        #expect(!screen.tellsOfLastFacts(at: start + after))
        #expect(screen.pose(at: start + after) == Pose(at: screen.place, hours: 45))
    }

    @Test
    mutating func `less motion ends it with the next step, and a hand keeps what it holds`() {
        journeys.change()
        journeys.screen.reducesMotion = true
        var held = journeys.screen
        journeys.screen.take(.rules, at: start + 0.2)
        let place = journeys.screen.place
        #expect(journeys.screen.pose(at: start + 0.2) == Pose(at: place, hours: 45))
        #expect(!journeys.screen.tellsOfLastFacts(at: start + 0.2))
        held.scroll(.touched(0), at: start + 0.4)
        #expect(held.isAway(at: start + 1) && held.pose(at: start + 1).zoom == 0)
        held.scroll(.rested, at: start + 1)
        #expect(held.pose(at: start + 1) == Pose(at: held.place, hours: 45))
    }
}
