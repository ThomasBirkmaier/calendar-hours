import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The settings in a window of their own, beside the figures.
struct SettingsBesideTests {
    private static let goal = Place.Question.goal
    private static let targets = Place.Question.targets
    private static let training = CalendarID("Training")

    private var journeys: Journeys

    init() throws {
        journeys = try Journeys()
        journeys.screen.take(.back, at: start - 9)
        journeys.screen.adapt(to: .window(1_120), at: start - 9)
    }

    /// Opens the settings and something in the window with the figures, long before the start.
    private mutating func prepare(_ target: Place.Open?) {
        for opened in [.settings(nil), target].compactMap(\.self) {
            journeys.screen.take(.tap(opened), at: start - 5)
        }
    }

    /// Returns whether the strip comes to rest where the place wants it.
    private func comesHome(_ screen: Screen) -> Bool {
        var rest = Pose(at: screen.place, in: screen.room.arrangement)
        rest.hours = 45
        return screen.pose(at: start + 6) == rest
    }

    @Test(arguments: [440.0, 756, 1_120])
    func `they open beside all that is open, and nothing moves there`(width: Double) {
        for opened in [Place.Open.hours(.month), .attendance(.week), .other(Self.training, .year)] {
            var screen = Screen.on()
            screen.adapt(to: .window(width), at: start)
            screen.take(.tap(opened), at: start)
            let before = screen
            screen.take(.tap(.settings(nil)), at: start)
            #expect(screen.place.beside == .settings(nil) && screen.place.open == opened)
            #expect(screen.goal == before.goal)
            screen.take(.tap(.settings(nil)), at: start)
            #expect(screen == before)
        }
    }

    @Test
    func `a question opens in them and closes before them`() {
        var screen = Screen.on()
        screen.adapt(to: .window(1_120), at: start)
        let steps: [(Place.Question?, Place.Open?)] = [
            (Self.goal, .settings(Self.goal)), (Self.targets, .settings(Self.targets)),
            (Self.targets, .settings(nil)), (Self.goal, .settings(Self.goal)), (nil, nil),
            (nil, .settings(nil)), (nil, nil),
        ]
        for (tapped, beside) in steps {
            screen.take(.tap(.settings(tapped)), at: start)
            #expect(screen.place.beside == beside && screen.place.open == nil)
        }
    }

    @Test
    func `the way back in the other window leaves them open`() {
        var screen = Screen.on()
        screen.adapt(to: .window(1_120), at: start)
        for step in [Step.tap(.settings(Self.goal)), .tap(.hours(.year)), .back, .back, .today] {
            screen.take(step, at: start)
            #expect(screen.place.beside == .settings(Self.goal))
        }
        // Another day starts anew, but nobody has closed the window of the settings.
        screen.take(.visit(week: 1_300), at: start)
        screen.comeBack(on: Day(15, 10, 2_026), at: start)
        #expect(screen.place.beside == .settings(Self.goal) && screen.place.day == screen.today)
    }

    @Test
    mutating func `without days on site the question for the goal closes`() {
        let scenario = Scenario()
        var screen = scenario.screen(nil)
        screen.adapt(to: .window(1_120), at: start)
        screen.take(.tap(.settings(Self.goal)), at: start)
        var without = scenario
        without.select("Commute", in: .commute, isSelected: false)
        screen.follow(without.facts, at: start)
        #expect(screen.place.beside == .settings(nil))
    }

    @Test
    func `at the first start they open beside the figures and show what the app proposes`() {
        var scenario = Scenario()
        scenario.settings = SettingsDocument()
        scenario.calendars = ["Work"]
        var screen = Screen.on(scenario.today)
        screen.adapt(to: .window(1_120), at: start)
        for _ in 1...2 {
            screen.openSettingsAtFirstStart(scenario.settings, scenario.facts, at: start)
            #expect(screen.place.beside == .settings(nil) && screen.place.open == nil)
        }
        let shown = ShownSettings(
            scenario.settings,
            SettingsMemory(),
            on: screen,
            scenario.facts,
            at: start,
        )
        #expect(shown.isProposal)
    }

    @Test(arguments: [nil, .hours(.month), .hours(.year)] as [Place.Open?])
    mutating func `the strip goes to a changed week and back to what the person reads`(
        target: Place.Open?
    ) throws {
        prepare(target)
        journeys.screen.take(.move(-1), at: start - 4)
        let before = journeys.screen
        journeys.change()
        let screen = journeys.screen
        #expect(screen.place == before.place)
        let arrival = try #require(journeys.arrival(after: start))
        #expect(screen.day(at: arrival) == Journeys.spring)
        #expect(screen.pose(at: arrival).zoom < 0.16)
        let read = before.place.day
        #expect(journeys.days(from: start, for: 4) == [read, Journeys.spring, read])
        #expect(screen.pose(at: start + 5) == before.pose(at: start - 0.1))
        // Nothing jumps, also not what stands beside an open month.
        let months = stride(from: 0, to: 4, by: frame)
            .map { screen.pose(at: start + $0).oneMonth }
        #expect(zip(months, months.dropFirst()).allSatisfy { abs($0 - $1) < 0.12 })
    }

    @Test(arguments: [Place.Open.attendance(.week), .other(training, .month)])
    mutating func `beside a rate or a calendar every change is seen in place`(target: Place.Open) {
        prepare(target)
        let before = journeys.screen
        journeys.change()
        #expect(journeys.screen == before && journeys.arrival(after: start) == nil)
    }

    @Test
    mutating func `what opens meanwhile ends the way, and the settings do not`() {
        prepare(nil)
        journeys.change()
        let away = journeys.screen
        for step in [Step.tap(.settings(Self.targets)), .tap(.settings(nil)), .rules] {
            var screen = away
            screen.take(step, at: start + 0.2)
            #expect(screen.tellsOfLastFacts(at: start + 0.2) && screen.isAway(at: start + 1))
            #expect(comesHome(screen))
        }
        for step in [Step.tap(.hours(.month)), .frame(.year), .visit(week: 1_300)] {
            var screen = away
            screen.take(step, at: start + 0.2)
            #expect(!screen.tellsOfLastFacts(at: start + 0.2) && !screen.isAway(at: start + 1))
            #expect(comesHome(screen))
        }
    }

    @Test
    mutating func `a hand takes the strip over for good`() {
        prepare(nil)
        journeys.change()
        journeys.screen.scroll(.touched(0), at: start + 1)
        journeys.screen.scroll(.rested, at: start + 1.5)
        let screen = journeys.screen
        #expect(!screen.tellsOfLastFacts(at: start + 1) && screen.place.day == Journeys.spring)
        #expect(screen.pose(at: start + 6).week == Double(Weeks.number(of: Journeys.spring)))
    }
}
