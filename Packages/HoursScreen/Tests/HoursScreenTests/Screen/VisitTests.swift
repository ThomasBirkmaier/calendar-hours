import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The journey of the strip from the settings to the week that a changed setting changes.
struct VisitTests {
    private static let week = Double(Weeks.number(of: Journeys.spring))

    private var journeys: Journeys

    init() throws { journeys = try Journeys() }

    @Test
    mutating func `[SR-0894f59c5ad2/AK-ns61] the strip goes to a new target, stays and comes home`()
        throws
    {
        journeys.change()
        let screen = journeys.screen
        let arrival = try #require(journeys.arrival(after: start))
        #expect(abs(arrival.timeIntervalSince(start) - 0.55) < 0.1)
        for moment in [arrival, arrival + 0.5, arrival + 1.04] {
            let pose = screen.pose(at: moment)
            #expect(abs(pose.week - Self.week) < 0.15 && pose.zoom < 0.16)
            #expect(pose.settings == 1)
        }
        let leaves = arrival + 1.05
        #expect(abs(screen.pose(at: leaves + 0.7).week - Pose(at: screen.place).week) < 0.5)
        #expect(screen.pose(at: leaves + 0.7).unit == .year)
        let rest = screen.restsFrom(at: start)
        #expect(rest < leaves + 1.7 && screen.pose(at: rest) == Pose(at: screen.place, hours: 45))
    }

    @Test
    mutating func `it is there only when the days of the week can be seen`() throws {
        // October began so near that the strip has come to it before it has grown.
        journeys.change(Journeys.target(30, from: Month(10, of: 2_026)))
        let arrival = try #require(journeys.arrival(after: start))
        let seen = journeys.screen.pose(at: arrival)
        #expect(seen.zoom > 0.1 && seen.zoom < 0.15)
        #expect(abs(seen.week.rounded() - seen.week) < 0.05)
    }

    @Test
    mutating func `the figures take the name of the week just before it and turn when it is there`()
        throws
    {
        journeys.change()
        let screen = journeys.screen
        #expect(
            journeys.days(from: start, for: 4) == [screen.today, Journeys.spring, screen.today]
        )
        let arrival = try #require(journeys.arrival(after: start))
        let named = stride(from: start, to: arrival, by: 0.001)
            .first { screen.day(at: $0) == Journeys.spring }
        let near = try #require(named)
        #expect(abs(abs(screen.motion.pose(at: near).week - Self.week) - 1.5) < 0.15)
        #expect(screen.tellsOfLastFacts(at: near))
        #expect(screen.tellsOfLastFacts(at: arrival - 0.001))
        #expect(!screen.tellsOfLastFacts(at: arrival))
        #expect(screen.day(at: arrival + 1.04) == Journeys.spring)
        #expect(screen.day(at: arrival + 1.06) == screen.today)
    }

    @Test
    mutating func `a new longest week waits for the arrival too`() throws {
        journeys.change()
        let arrival = try #require(journeys.arrival(after: start))
        journeys.screen.fit(journeys.picture(longest: 60), at: start + 0.1)
        let hours = { [screen = journeys.screen] in screen.pose(at: arrival + $0).hours }
        #expect(hours(-0.01) == 45 && hours(0.2) > 45 && hours(1) > 59.9)
        // A reading that comes later is seen as soon as it is there.
        journeys.screen.fit(journeys.picture(longest: 50), at: arrival + 0.5)
        #expect(journeys.screen.pose(at: arrival + 1.5).hours < 50.1)
        #expect(journeys.arrival(after: arrival + 0.5) == nil)
    }

    @Test
    mutating func `a strip that is already there turns at once and stays as long again`() throws {
        journeys.change()
        let arrival = try #require(journeys.arrival(after: start))
        let next = arrival + 0.8
        journeys.change(at: next)
        #expect(journeys.arrival(after: next) == nil)
        #expect(journeys.screen.day(at: next + 1) == Journeys.spring)
        #expect(journeys.screen.day(at: next + 1.1) == journeys.screen.today)
    }

    @Test
    mutating func `another change on the way leads on to its own week`() throws {
        journeys.change()
        journeys.screen.fit(journeys.picture(longest: 60), at: start + 0.1)
        let seen = journeys.screen.pose(at: start + 0.2)
        let title = TitleChange(title: EventTitle("May Day"), list: .holidays, isSelected: true)
        journeys.change(.title(title), at: start + 0.2)
        let screen = journeys.screen
        #expect(abs(screen.pose(at: start + 0.2).week - seen.week) < 1e-6)
        let arrival = try #require(journeys.arrival(after: start + 0.2))
        // Its Thursday says that it belongs to April.
        #expect(screen.day(at: arrival) == Day(30, 4, 2_026))
        // What the first change has brought waits as well, so all of it turns at once.
        #expect(
            screen.pose(at: arrival - 0.01).hours == 45 && screen.pose(at: arrival + 1).hours > 59
        )
    }

    @Test(arguments: [0.1, 0.4, 1.0, 1.5])
    mutating func `a hand on the strip goes first, and the strip goes home when it has left`(
        after: Double
    ) {
        journeys.change()
        let touch = start + after
        let seen = journeys.screen.pose(at: touch)
        journeys.screen.scroll(.touched(0), at: touch)
        #expect(journeys.arrival(after: touch) == nil)
        #expect(abs(journeys.screen.pose(at: touch).week - seen.week) < 1e-6)
        let later = touch + 5
        let held = journeys.screen.motion.pose(at: later)
        #expect(held.zoom == 0)
        journeys.screen.scroll(.moved(-3 * 56), at: later)
        journeys.screen.scroll(.lifted, at: later)
        #expect(journeys.screen.tellsOfWeekUnderCursor(at: later))
        #expect(abs(journeys.screen.motion.pose(at: later).week - held.week + 3) < 0.01)
        journeys.screen.scroll(.rested, at: later)
        let screen = journeys.screen
        let stays = screen.pose(at: later + 1)
        #expect(stays.week == stays.week.rounded() && stays.zoom == 0)
        #expect(screen.tellsOfWeekUnderCursor(at: later + 1))
        #expect(screen.day(at: later + 1) != screen.today && screen.place.day == screen.today)
        #expect(screen.day(at: later + 1.06) == screen.today)
        #expect(screen.pose(at: later + 5) == Pose(at: screen.place, hours: 45))
    }

    @Test
    mutating func `a flick among the weeks runs on and lands on a week`() {
        journeys.change()
        let touch = start + 1.2
        journeys.screen.scroll(.touched(0), at: touch)
        let landing = journeys.screen.landing(near: -200, at: touch)
        #expect(abs(landing + 4 * 56) < 28.1 && landing != 0)
        let tap = journeys.screen.tappedStep(at: Spot(left: 220 + 56, top: 700), touch)
        #expect(tap == .visit(week: Weeks.number(of: Journeys.spring) + 1))
    }

    @Test
    mutating func `a tap on another week ends the look and goes to it in the year`() {
        journeys.change()
        let other = Weeks.number(of: Journeys.spring) + 2
        let touch = start + 1.2
        journeys.screen.take(.visit(week: other), at: touch)
        #expect(journeys.screen.place.day == Weeks.thursday(of: other))
        #expect(journeys.screen.tellsOfWeekUnderCursor(at: touch + 0.1))
        #expect(journeys.screen.pose(at: touch + 3) == Pose(at: journeys.screen.place, hours: 45))
    }

    @Test
    mutating func `what opens above or in the settings leaves the strip on its way`() {
        journeys.change()
        let arrival = journeys.arrival(after: start)
        for step in [Step.tap(.settings(.targets)), .rules, .rules, .back] {
            journeys.screen.take(step, at: start + 0.1)
            #expect(journeys.arrival(after: start + 0.1) == arrival)
        }
    }

    @Test(arguments: [0.1, 0.4, 1.2, 1.9])
    mutating func `[SR-0894f59c5ad2/AK-ndhz] who closes the settings reads the present week`(
        after: Double
    ) {
        journeys.change()
        journeys.screen.fit(journeys.picture(longest: 60), at: start + 0.05)
        let close = start + after
        let seen = journeys.screen.pose(at: close)
        journeys.screen.take(.tap(.settings(nil)), at: close)
        let screen = journeys.screen
        #expect(abs(screen.pose(at: close).week - seen.week) < 1e-6)
        #expect(journeys.days(from: close, for: 3) == [screen.today])
        #expect(!screen.tellsOfLastFacts(at: close))
        #expect(screen.pose(at: close + 3) == Pose(at: screen.place, hours: 60))
    }

    @Test(arguments: [OtherHand.pinch, .swipe])
    mutating func `other fingers end the look as well`(hand: OtherHand) {
        journeys.change()
        hand.act(on: &journeys.screen, at: start + 1)
        let screen = journeys.screen
        #expect(screen.day(at: start + 9) == screen.place.day)
        #expect(screen.pose(at: start + 9) == Pose(at: screen.place, hours: 45))
    }

    @Test
    mutating func `[SR-29bf303a5f31/AK-qnnr] a change stays in place where nothing may move`() {
        var (held, calm, closed, large) = (journeys, journeys, journeys, journeys)
        held.screen.scroll(.touched(0), at: start)
        calm.screen.reducesMotion = true
        closed.screen.take(.back, at: start - 5)
        // The screen is a list then and has no strip.
        large.screen.adapt(
            to: Room(size: Size(width: 440, height: 860), text: 3),
            at: start,
        )
        for before in [held, calm, closed, large] {
            var changed = before
            changed.change()
            #expect(changed.screen == before.screen)
        }
        journeys.change(.goal(nil))
        #expect(journeys.arrival(after: start) == nil)
        #expect(journeys.screen.restsFrom(at: start) == .distantPast)
    }

    @Test
    mutating func `a clock that is set back ends the look`() {
        journeys.change()
        let screen = journeys.screen
        #expect(
            screen.day(at: start - 60) == screen.today && !screen.tellsOfLastFacts(at: start - 60)
        )
        #expect(screen.pose(at: start - 60).week == Pose(at: screen.place).week)
        journeys.screen.scroll(.touched(0), at: start + 1)
        journeys.screen.scroll(.rested, at: start + 1)
        #expect(journeys.screen.day(at: start - 60) == screen.today)
    }
}
