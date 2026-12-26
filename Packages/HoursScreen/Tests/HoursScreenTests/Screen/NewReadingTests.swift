import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// What stays open on the screen when a new reading knows less about it.
///
/// The picture follows the place and the page the facts, so both are looked at together.
struct NewReadingTests {
    private static let training = CalendarID("Training")
    private let saturday = Day(17, 10, 2_026)

    private var scenario = Scenario()

    init() {
        scenario.addOther("Training", 18..<20, on: scenario.today)
        scenario.add("Shift", on: saturday, at(9)..<at(12))
    }

    /// Returns the screen once it has heard of the facts, before anything has moved.
    private func followed(_ screen: Screen) -> Screen {
        var screen = screen
        screen.follow(scenario.facts, at: start + 5)
        return screen
    }

    @Test(
        arguments: [
            (.week, nil), (.month, .hours(.month)), (.year, .hours(.year)),
        ] as [(Period.Unit, Place.Open?)]
    )
    mutating func `a calendar that gets a role elsewhere closes, and what lies behind it stays`(
        unit: Period.Unit,
        behind: Place.Open?,
    ) {
        let open = scenario.screen(.other(Self.training, unit))
        #expect(followed(open) == open)
        scenario.assign(.work, to: "Training")
        // The page is right before the screen has heard of it.
        #expect(OpenState(of: open, at: start + 5, scenario.facts).open == behind)
        let screen = followed(open)
        #expect(screen.place.open == behind && screen.pose(at: start + 5).events == 1)
        let rest = screen.restsFrom(at: start + 5)
        #expect(screen.pose(at: rest).events == 0)
        let page = scenario.home(on: screen, at: rest).figures
        #expect(page?.opened == nil && page?.others?.all.isEmpty != false)
    }

    @Test
    mutating func `the last calendar that leaves the device takes its events with it`() {
        let open = scenario.screen(.other(Self.training, .week))
        scenario.removeCalendar("Training")
        let screen = followed(open)
        #expect(screen.place.open == nil)
        #expect(scenario.home(on: screen, at: start + 5).figures?.opened == nil)
    }

    @Test
    mutating func `a day whose only event has gone closes with its row`() {
        var open = scenario.screen(.hours(.week))
        open.take(.day(saturday), at: start)
        #expect(followed(open).place.shownDay == saturday)
        #expect(scenario.home(on: open, at: start + 5).figures?.shownDay != nil)
        scenario.events.removeAll { $0.calendar == CalendarID(Scenario.work) }
        // The page is right before the screen has heard of it.
        #expect(scenario.home(on: open, at: start + 5).figures?.shownDay == nil)
        let screen = followed(open)
        #expect(screen.place.shownDay == nil && screen.place.open == .hours(.week))
    }

    @Test
    mutating func `a weekday keeps its row and its page without an event`() {
        var open = scenario.screen(.hours(.week))
        open.take(.day(scenario.today), at: start)
        #expect(followed(open) == open)
        // Without the work calendar nothing is known about the hours of a day.
        scenario.removeCalendar(Scenario.work)
        #expect(followed(open).place.shownDay == nil)
    }

    @Test
    mutating func `an event that is read ends when its row has it no more`() {
        let friday = saturday.advanced(by: -1)
        scenario.add("Review", on: friday, at(9)..<at(10))
        scenario.add("Workshop", on: friday, at(13)..<at(15))
        scenario.addOther("Training", 18..<20, on: friday)
        var open = scenario.screen(nil)
        open.adapt(to: .window(1_120), at: start)
        open.take(.event(DayEvent(day: friday, position: 1)), at: start)
        #expect(followed(open) == open)
        var ofTraining = scenario.screen(.other(Self.training, .week))
        ofTraining.adapt(to: .window(1_120), at: start)
        ofTraining.take(.event(DayEvent(day: friday, position: 0)), at: start)
        #expect(followed(ofTraining) == ofTraining)
        var unread = open
        unread.follow(scenario.unread, at: start + 5)
        #expect(unread.place.event != nil)
        scenario.events.removeAll { $0.title.text == "Review" }
        #expect(followed(open).place.event == nil && followed(open).place.day == open.place.day)
        #expect(followed(ofTraining).place.event != nil)
        // Without the work calendar nothing is known about the hours of a day.
        scenario.removeCalendar(Scenario.work)
        open.take(.event(DayEvent(day: friday, position: 0)), at: start)
        #expect(followed(open).place.event == nil)
    }

    @Test
    mutating func `before a reading counts everything stays open`() {
        var open = scenario.screen(.other(Self.training, .week))
        open.take(.day(saturday), at: start)
        open.follow(scenario.unread, at: start + 5)
        #expect(open.place.open != nil && open.place.shownDay == saturday)
        scenario.access = .denied
        open.follow(scenario.facts, at: start + 5)
        #expect(open.place.open != nil && open.place.shownDay == nil)
    }
}
