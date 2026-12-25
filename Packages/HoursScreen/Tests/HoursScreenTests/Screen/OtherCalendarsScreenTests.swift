import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// How the screen follows calendars that get a role or go from the device while they are open.
struct OtherCalendarsScreenTests {
    private static let training = CalendarID("Training")

    private var scenario = Scenario()

    init() { scenario.addOther("Training", 18..<20, on: scenario.today) }

    /// Returns a screen on which some things have been tapped, at rest.
    private func screen(after taps: Place.Open...) -> Screen {
        var screen = Screen.on(scenario.today)
        for tap in taps { screen.take(.tap(tap), at: start - 9) }
        return screen
    }

    @Test(arguments: [true, false])
    mutating func `a calendar that is none any more is closed after the settings as well`(
        hasRole: Bool
    ) {
        var screen = screen(after: .other(Self.training, .week), .settings(nil))
        if hasRole {
            scenario.assign(.work, to: "Training")
        } else {
            scenario.removeCalendar("Training")
        }
        screen.follow(scenario.facts, at: start)
        #expect(screen.place.open == .settings(nil))
        screen.take(.tap(.settings(nil)), at: start)
        #expect(screen.place == Place(today: scenario.today))
        screen.drag(along: .down, by: 200, speed: 0, at: start + 2)
        #expect(screen.place.open == .hours(.week))
    }

    @Test
    mutating func `what lies behind it is open then, and one step leads back from there`() {
        scenario.addOther("Study", 18..<20, on: scenario.today)
        var screen = screen(after: .others(.month), .other(Self.training, .month))
        scenario.removeCalendar("Training")
        screen.follow(scenario.facts, at: start)
        #expect(screen.place.open == .others(.month) && screen.place.showsList)
        // Without any other calendar there is no list either, and the month stays on show.
        scenario.removeCalendar("Study")
        screen.follow(scenario.facts, at: start)
        #expect(screen.place.open == .hours(.month) && !screen.place.showsList)
        screen.take(.back, at: start)
        #expect(screen.place == Place(today: scenario.today))
    }

    @Test
    func `nothing closes while the calendar is there or nobody knows`() {
        let before = screen(after: .others(.week), .other(Self.training, .week))
        for facts in [scenario.facts, scenario.unread] {
            var screen = before
            screen.follow(facts, at: start)
            #expect(screen == before)
        }
    }
}
