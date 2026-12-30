import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The way of the strip to a changed week while the settings of a window are open.
struct WindowVisitTests {
    /// Thursday, 4 March 2027, the day that stands for the first week of its month.
    private static let nextSpring = Day(4, 3, 2_027)
    private static let training = CalendarID("Training")

    private var journeys: Journeys

    init() throws { journeys = try Journeys() }

    /// Opens the settings in a window, long before the start, above something and in some week.
    private mutating func prepare(_ width: Double, _ open: Place.Open?, weeks: Int = 0) {
        let settings = Step.tap(.settings(nil))
        journeys.screen.take(settings, at: start - 9)
        journeys.screen.adapt(to: .window(width), at: start - 9)
        for step in [open.map(Step.tap), settings].compactMap(\.self) {
            journeys.screen.take(step, at: start - 9)
        }
        if weeks != 0 {
            let week = Weeks.number(of: journeys.screen.today) + weeks
            journeys.screen.take(.visit(week: week), at: start - 5)
        }
    }

    /// Returns the poses of some seconds.
    private func poses(for seconds: Double) -> [Pose] {
        stride(from: 0, to: seconds, by: frame).map { journeys.screen.pose(at: start + $0) }
    }

    @Test(
        arguments: [756.0, 1_120],
        [nil, .hours(.month), .hours(.year), .attendance(.week), .other(training, .month)]
            as [Place.Open?],
    )
    mutating func `[SR-0894f59c5ad2/AK-z3ch] in a wide one only the glass goes there and back`(
        width: Double,
        open: Place.Open?,
    ) throws {
        prepare(width, open, weeks: -8)
        let before = journeys.screen
        let read = before.place.day
        journeys.change()
        #expect(journeys.screen.place == before.place)
        let arrival = try #require(journeys.arrival(after: start))
        #expect(journeys.screen.day(at: arrival) == Journeys.spring)
        #expect(journeys.days(from: start, for: 4) == [read, Journeys.spring, read])
        let poses = poses(for: 4)
        #expect(poses.allSatisfy { $0.zoom == 5 && $0.firstWeek == poses[0].firstWeek })
        #expect(journeys.screen.unit(at: arrival) == .year)
        #expect(journeys.screen.pose(at: start + 5) == before.pose(at: start - 0.1))
    }

    @Test
    mutating func `in a narrow one it goes to weeks as on a phone, and back to the week`() throws {
        prepare(440, nil, weeks: -8)
        let before = journeys.screen
        journeys.change()
        let arrival = try #require(journeys.arrival(after: start))
        #expect(journeys.screen.day(at: arrival) == Journeys.spring)
        #expect(journeys.screen.pose(at: arrival).zoom < 0.16)
        #expect(journeys.screen.unit(at: arrival) == .week)
        let read = before.place.day
        #expect(journeys.days(from: start, for: 4) == [read, Journeys.spring, read])
        #expect(journeys.screen.pose(at: start + 5) == before.pose(at: start - 0.1))
    }

    @Test
    mutating func `a week of another year is seen among its weeks`() throws {
        prepare(1_120, nil)
        journeys.change(Journeys.target(30, from: Month(3, of: 2_027)))
        let arrival = try #require(journeys.arrival(after: start))
        #expect(journeys.screen.day(at: arrival) == Self.nextSpring)
        #expect(journeys.screen.pose(at: arrival).zoom < 0.16)
        #expect(journeys.days(from: start, for: 4).last == journeys.screen.today)
    }

    @Test
    mutating func `a hand in the year reads the week to which it brings the glass`() {
        prepare(1_120, nil)
        journeys.change()
        journeys.screen.scroll(.touched(0), at: start + 1)
        journeys.screen.scroll(.rested, at: start + 1.5)
        let screen = journeys.screen
        #expect(!screen.tellsOfLastFacts(at: start + 1) && screen.place.day == Journeys.spring)
        #expect(screen.place.isInSettings && screen.journey == nil)
        let rest = screen.pose(at: start + 6)
        #expect(rest.week == Double(Weeks.number(of: Journeys.spring)) && rest.zoom == 5)
    }

    @Test
    mutating func `a question leaves the strip on its way, and what closes them ends it`() {
        prepare(1_120, nil)
        journeys.change()
        for step in [Step.tap(.settings(.targets)), .rules] {
            var screen = journeys.screen
            screen.take(step, at: start + 0.2)
            #expect(screen.tellsOfLastFacts(at: start + 0.2) && screen.isAway(at: start + 1))
        }
        for step in [Step.tap(.settings(nil)), .back, .frame(.month), .visit(week: 1_300)] {
            var screen = journeys.screen
            screen.take(step, at: start + 0.2)
            #expect(!screen.tellsOfLastFacts(at: start + 0.2) && !screen.isAway(at: start + 1))
            var rest = Pose(at: screen.place, in: screen.room.arrangement)
            rest.hours = 45
            #expect(screen.pose(at: start + 6) == rest)
        }
    }

    @Test
    mutating func `nothing changes before the settings are open`() {
        prepare(1_120, nil)
        journeys.screen.take(.back, at: start - 4)
        let before = journeys.screen
        journeys.change()
        #expect(journeys.screen == before && journeys.arrival(after: start) == nil)
    }
}
