import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The settings in the window of a Mac, above the figures or beside them.
struct WindowSettingsTests {
    private static let widths = [440.0, 756, 1_120]
    private static let goal = Place.Question.goal
    private static let targets = Place.Question.targets
    private static let training = CalendarID("Training")

    /// Returns a window after some steps.
    private func window(_ width: Double, _ steps: Step...) -> Screen {
        var screen = Screen.on()
        screen.adapt(to: .window(width), at: start)
        for step in steps { screen.take(step, at: start) }
        return screen
    }

    @Test(arguments: widths)
    func `they open above all that is open, and it is still open after them`(width: Double) {
        for opened in [Place.Open.hours(.month), .attendance(.week), .other(Self.training, .year)] {
            let before = window(width, .tap(opened))
            for close in [Step.tap(.settings(nil)), .back] {
                var screen = before
                screen.take(.tap(.settings(nil)), at: start)
                #expect(screen.place.open == .settings(nil) && screen.place.below == opened)
                #expect(screen.goal.settings == 1 && screen.goal.zoom == 5)
                screen.take(close, at: start)
                #expect(screen.place == before.place && screen.goal == before.goal)
            }
        }
    }

    @Test
    func `a question opens in them and closes before them`() {
        var screen = window(1_120)
        let steps: [(Step, Place.Open?)] = [
            (.tap(.settings(Self.goal)), .settings(Self.goal)),
            (.tap(.settings(Self.targets)), .settings(Self.targets)),
            (.tap(.settings(Self.targets)), .settings(nil)),
            (.tap(.settings(Self.goal)), .settings(Self.goal)), (.back, .settings(nil)),
            (.back, nil), (.tap(.settings(Self.goal)), .settings(Self.goal)),
            (.tap(.settings(nil)), nil),
        ]
        for (step, open) in steps {
            screen.take(step, at: start)
            #expect(screen.place.open == open)
        }
    }

    @Test(arguments: widths)
    func `the week that is read meanwhile is read after them, and on a phone that of today`(
        width: Double
    ) {
        let settings = Step.tap(.settings(nil))
        for way in [Step.move(-1), .visit(week: 1_300), .move(1)] {
            var screen = window(width, settings, way)
            let read = screen.place.day
            #expect(read != screen.today && screen.place.isInSettings)
            screen.take(settings, at: start)
            #expect(screen.place.day == read && screen.place.open == nil)
            screen.take(settings, at: start)
            screen.take(.today, at: start)
            #expect(screen.place.day == screen.today && screen.place.isInSettings)
        }
        var phone = Screen.on()
        for step in [settings, .move(-1), settings] { phone.take(step, at: start) }
        #expect(phone.place.day == phone.today)
    }

    @Test(arguments: widths)
    func `[SR-93d00e07a1fa/AK-s44m] a command for another length of time closes them`(width: Double)
    {
        for unit in Period.Unit.allCases {
            let screen = window(width, .tap(.settings(Self.goal)), .frame(unit))
            #expect(!screen.place.isInSettings && screen.place.unit == unit)
        }
        var phone = Screen.on()
        for step in [Step.tap(.settings(nil)), .frame(.month)] { phone.take(step, at: start) }
        #expect(phone.place.isInSettings)
    }

    @Test
    func `the hours of the week close them where the days always stand`() {
        let screen = window(1_120, .tap(.hours(.year)), .tap(.settings(nil)), .tap(.hours(.week)))
        #expect(screen.place.open == nil)
    }

    @Test
    func `an event is read beside them, and the way back leads out of them first`() {
        let event = DayEvent(day: Day(14, 10, 2_026), position: 0)
        var screen = window(1_120, .tap(.settings(nil)), .event(event))
        #expect(screen.place.event == event && screen.place.isInSettings)
        screen.take(.back, at: start)
        #expect(screen.place.event == event && !screen.place.isInSettings)
        screen.take(.back, at: start)
        #expect(screen.place.event == nil)
    }

    @Test
    func `another day starts without them`() {
        var screen = window(1_120, .tap(.settings(Self.goal)))
        screen.comeBack(on: screen.today, at: start)
        #expect(screen.place.open == .settings(Self.goal))
        screen.comeBack(on: Day(15, 10, 2_026), at: start)
        #expect(screen.place.open == nil && screen.place.day == screen.today)
    }

    @Test
    mutating func `without days on site the question for the goal closes`() {
        let scenario = Scenario()
        var screen = scenario.screen(nil)
        screen.adapt(to: .window(1_120), at: start)
        screen.take(.tap(.settings(Self.goal)), at: start)
        var without = scenario
        without.assign(nil, to: Scenario.commute)
        screen.follow(without.facts, at: start)
        #expect(screen.place.open == .settings(nil))
    }

    @Test(arguments: widths)
    func `at the first start they open and show what the app proposes`(width: Double) {
        var scenario = Scenario()
        scenario.settings = SettingsDocument()
        scenario.calendars = ["Work"]
        var screen = window(width)
        for _ in 1...2 {
            screen.openSettingsAtFirstStart(scenario.settings, scenario.facts, at: start)
            #expect(screen.place.open == .settings(nil))
        }
        #expect(scenario.shown(on: screen, at: start).isProposal)
        let page = scenario.home(on: screen, at: screen.restsFrom(at: start))
        #expect(page.settings?.introduction?.hasPrefix("Found in your calendars") == true)
        #expect(page.figures?.settings.text == "Start" && page.figures?.settings.change != nil)
    }

    @Test(arguments: widths)
    func `[SR-93d00e07a1fa/AK-tchx] a step beside them goes on by a year`(width: Double) {
        let screen = window(width, .tap(.settings(nil)), .move(1))
        #expect(screen.today.month.year == 2_026)
        #expect(screen.place.day.month.year == 2_027 && screen.place.isInSettings)
    }
}
