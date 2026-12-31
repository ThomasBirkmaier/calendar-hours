import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// What stays open while the person goes from period to period, the hours that are marked
/// meanwhile, and the one tap that closes all of it.
struct OpenCalendarPeriodTests {
    private typealias Subject = SpokenHome.Element.Subject

    private static let training = CalendarID("Training")
    /// The widths of a window in which the calendars have a list, and of a wide one.
    private static let widths = [440.0, 1_120]

    private let today = Day(14, 10, 2_026)

    /// Returns a screen in a window on which something has been opened and then more has been done.
    private func screen(
        _ width: Double,
        with open: Place.Open?,
        then steps: Step...,
    ) -> Screen {
        var screen = Screen.on(today)
        screen.adapt(to: .window(width), at: start)
        if let open { screen.take(.tap(open), at: start) }
        for step in steps { screen.take(step, at: start) }
        return screen
    }

    /// Returns the lengths of the periods whose hours have a frame once everything rests.
    private func marked(_ screen: Screen) -> [Period.Unit] {
        let (pose, room) = (screen.pose(at: start + 9), screen.room)
        let frames = room.frames(pose).compactMap(\.block)
        return Period.Unit.allCases.filter { unit in
            let hours = room.box(of: unit, isOnSite: false, pose)
            return frames.contains { frame in
                frame.top <= hours.top + 1 && frame.bottom >= hours.bottom - 1
                    && frame.right <= hours.right + 1
            }
        }
    }

    @Test(arguments: widths)
    func `[SR-6c7468715e26/AK-xbs8] an open calendar goes on to the month`(width: Double) {
        let open = Place.Open.other(Self.training, .week)
        let screen = screen(width, with: open, then: .tap(.hours(.month)))
        #expect(screen.place.open == .other(Self.training, .month))
    }

    @Test(arguments: widths)
    func `[SR-6c7468715e26/AK-j4dg] an open calendar goes on to the year`(width: Double) {
        let open = Place.Open.other(Self.training, .month)
        let screen = screen(width, with: open, then: .tap(.hours(.year)))
        #expect(screen.place.open == .other(Self.training, .year))
    }

    @Test(arguments: widths)
    func `[SR-6c7468715e26/AK-btjx] an open calendar goes back to the week`(width: Double) {
        let open = Place.Open.other(Self.training, .month)
        let screen = screen(width, with: open, then: .tap(.hours(.week)))
        #expect(screen.place.open == .other(Self.training, .week) && screen.place.day == today)
    }

    @Test
    func `[SR-6c7468715e26/AK-brhp] the open list goes on to the year`() {
        let screen = screen(440, with: .others(.week), then: .tap(.hours(.year)))
        #expect(screen.place.open == .others(.year))
    }

    @Test
    func `the calendar that the list marks goes on with it`() {
        let open = Place.Open.other(Self.training, .week)
        let screen = screen(440, with: open, then: .tap(.others(.week)), .tap(.hours(.year)))
        #expect(screen.place.open == .others(.year))
        #expect(screen.place.calendarOnStrip == Self.training)
    }

    @Test
    func `[SR-6c7468715e26/AK-hrnd] the titles of the work go on to the year`() {
        let screen = screen(440, with: .work(.month), then: .tap(.hours(.year)))
        #expect(screen.place.open == .work(.year))
    }

    @Test(arguments: widths)
    func `[SR-6c7468715e26/AK-b59c] the hours that are open lead back to the week`(width: Double) {
        for unit in [Period.Unit.month, .year] {
            let open = Place.Open.other(Self.training, unit)
            let screen = screen(width, with: open, then: .tap(.hours(unit)))
            #expect(screen.place.open == .other(Self.training, .week))
        }
    }

    @Test(arguments: widths)
    func `[SR-6c7468715e26/AK-sscy] the hours of the week close a calendar of the week`(
        width: Double
    ) {
        let open = Place.Open.other(Self.training, .week)
        let screen = screen(width, with: open, then: .tap(.hours(.week)))
        #expect(screen.place.open == nil && screen.place.day == today)
    }

    @Test(arguments: widths)
    func `[SR-6c7468715e26/AK-s4c4] a rate takes the place of an open calendar`(width: Double) {
        let open = Place.Open.other(Self.training, .week)
        let screen = screen(width, with: open, then: .tap(.attendance(.month)))
        #expect(screen.place.open == .attendance(.month) && screen.place.calendarOnStrip == nil)
    }

    @Test
    func `below the settings of a phone the hours open the same for their period`() {
        var place = Place(today: today)
        for unit in [Period.Unit.week, .month] {
            for open in [Place.Open.other(Self.training, .week), .settings(nil), .hours(unit)] {
                place.tap(open, home: today)
            }
            // They are not marked there, so they never close anything.
            #expect(place.open == .other(Self.training, unit))
            place.close(home: today)
        }
    }

    @Test
    func `[SR-b9632ae679c1/AK-fnb6] one tap closes a calendar and the list behind it`() {
        let calendar = Step.tap(.other(Self.training, .year))
        let screen = screen(440, with: .others(.year), then: calendar, .close)
        #expect(screen.place == Place(today: today))
    }

    @Test
    func `[SR-b9632ae679c1/AK-jjhg] one tap closes the list of a month`() {
        let screen = screen(440, with: .hours(.month), then: .tap(.others(.month)), .close)
        #expect(screen.place == Place(today: today))
    }

    @Test
    func `[SR-b9632ae679c1/AK-bg2n] the week that is read stays`() {
        let open = Place.Open.other(Self.training, .week)
        let before = screen(440, with: open, then: .move(-3))
        #expect(before.place.day != today)
        let closed = screen(440, with: open, then: .move(-3), .close)
        #expect(closed.place.open == nil && closed.place.day == before.place.day)
    }

    @Test
    func `closing takes the settings and the events of a day with it`() {
        #expect(screen(440, with: .settings(nil), then: .close).place == Place(today: today))
        #expect(screen(440, with: .hours(.week), then: .day(today), .close).place.shownDay == nil)
    }

    @Test
    func `[SR-b9632ae679c1/AK-hjrb] at rest there is nothing to close`() {
        var scenario = Scenario()
        scenario.addOther("Training", 18..<20, on: scenario.today)
        let line = scenario.others()
        #expect(line?.step == .tap(.others(.week)) && line?.closing == nil)
    }

    @Test
    func `[SR-1e21151cb9d1/AK-qzj3] the list of a week marks its hours`() {
        #expect(marked(screen(440, with: nil)).isEmpty)
        #expect(marked(screen(440, with: .others(.week))) == [.week])
    }

    @Test
    func `[SR-1e21151cb9d1/AK-qnbt] the mark goes with an open calendar to the month`() {
        let open = Place.Open.other(Self.training, .week)
        #expect(marked(screen(440, with: open)) == [.week])
        #expect(marked(screen(440, with: open, then: .tap(.hours(.month)))) == [.month])
        #expect(marked(screen(440, with: .work(.year))) == [.year])
    }

    @Test
    func `[SR-1e21151cb9d1/AK-d7sw] nothing is marked once the calendar has closed`() {
        let open = Place.Open.other(Self.training, .week)
        #expect(marked(screen(440, with: open, then: .close)).isEmpty)
    }
}
