import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The title whose events are open, among those of a calendar or of the work.
struct TitlePlaceTests {
    private static let today = Day(14, 10, 2_026)
    private static let training = CalendarID("Training")

    private let run = EventTitle("Run")

    /// Returns a screen on which something has been opened and then a title.
    private func screen(_ open: Place.Open, width: Double = 440) -> Screen {
        var screen = Screen.on(Self.today)
        screen.adapt(to: Room(size: Size(width: width, height: 860)), at: start)
        for step in [Step.tap(open), .title(run)] { screen.take(step, at: start) }
        return screen
    }

    @Test
    func `one title is open at a time, and its row closes it again however it is written`() {
        var screen = screen(.other(Self.training, .week))
        #expect(screen.place.title == run)
        screen.take(.title(EventTitle("Ride")), at: start)
        #expect(screen.place.title == EventTitle("Ride"))
        screen.take(.title(EventTitle(" RIDE")), at: start)
        #expect(screen.place.title == nil && screen.place.open == .other(Self.training, .week))
    }

    @Test(arguments: [nil, .hours(.month), .others(.month), .settings(nil)] as [Place.Open?])
    func `no title opens where none stands`(open: Place.Open?) {
        var place = Place(today: Self.today, after: [open].compactMap(\.self))
        place.toggle(run)
        #expect(place.title == nil)
    }

    @Test(
        arguments: [
            .move(1), .visit(week: Weeks.number(of: Day(14, 11, 2_026))), .frame(.year),
            .frame(.week), .tap(.work(.year)), .tap(.other(CalendarID("Study"), .month)),
            .tap(.hours(.month)), .tap(.others(.month)), .back,
        ] as [Step]
    )
    func `it closes with its period, its length and its calendar`(step: Step) {
        for open in [Place.Open.work(.month), .other(Self.training, .month)] {
            var screen = screen(open)
            #expect(screen.place.title == run)
            screen.take(step, at: start)
            #expect(screen.place.title == nil)
            // Nothing brings it back.
            screen.take(.tap(open), at: start)
            screen.take(.today, at: start)
            #expect(screen.place.title == nil)
        }
    }

    @Test(
        arguments: [
            .visit(week: Weeks.number(of: Day(20, 10, 2_026))), .today, .rules, .move(0),
        ] as [Step]
    )
    func `it stays open while the same period is read`(step: Step) {
        var screen = screen(.work(.month))
        screen.take(step, at: start)
        #expect(screen.place.title == run && screen.place.open == .work(.month))
    }

    @Test
    func `it is open again after the settings, unless these lead to another period`() {
        var screen = screen(.other(Self.training, .month))
        screen.take(.tap(.settings(nil)), at: start)
        screen.take(.back, at: start)
        #expect(screen.place.title == run)
        var earlier = Screen.on(Self.today)
        for step in [
            Step.tap(.work(.month)), .move(-1), .title(run), .tap(.settings(nil)), .back,
        ] { earlier.take(step, at: start) }
        #expect(earlier.place.open == .work(.month) && earlier.place.title == nil)
    }

    @Test
    func `each step back is seen: it closes the calendar with the title that is open in it`() {
        var screen = screen(.other(Self.training, .month))
        let opens = (0..<3)
            .map { _ in
                screen.take(.back, at: start)
                return screen.place.open
            }
        #expect(opens == [.hours(.month), nil, nil])
    }

    @Test
    func `nothing on the strip moves with a title`() {
        let before = Scenario().screen(.work(.month))
        var screen = before
        screen.take(.title(run), at: start + 2)
        #expect(screen.pose(at: start + 2.1) == before.pose(at: start + 2.1))
        #expect(screen.restsFrom(at: start + 2) <= start + 2)
    }
}
