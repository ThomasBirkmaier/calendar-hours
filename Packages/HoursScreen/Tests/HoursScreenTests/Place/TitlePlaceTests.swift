import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The title whose events are open, among those of a calendar or of the work.
struct TitlePlaceTests {
    private static let today = Day(14, 10, 2_026)
    private static let training = CalendarID("Training")

    private let run = EventTitle("Run")

    /// Returns the title whose events are on show at a moment, by default once everything rests.
    private func title(on screen: Screen, at moment: Date = .distantFuture) -> EventTitle? {
        OpenState(of: screen, at: moment, .none(on: Self.today)).title
    }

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
        #expect(title(on: screen) == run)
        screen.take(.title(EventTitle("Ride")), at: start)
        #expect(title(on: screen) == EventTitle("Ride"))
        screen.take(.title(EventTitle(" RIDE")), at: start)
        #expect(title(on: screen) == nil && screen.place.open == .other(Self.training, .week))
    }

    @Test(arguments: [nil, .hours(.month), .others(.month), .settings(nil)] as [Place.Open?])
    func `no title opens where none stands`(open: Place.Open?) {
        var place = Place(today: Self.today, after: [open].compactMap(\.self))
        place.toggle(run, in: place.period(place.unit))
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
            #expect(title(on: screen) == run)
            screen.take(step, at: start + 1)
            #expect(title(on: screen) == nil)
            // Nothing brings it back.
            screen.take(.today, at: start + 9)
            #expect(title(on: screen) == nil)
            screen.take(.tap(open), at: start + 18)
            #expect(title(on: screen) == nil)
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
        #expect(title(on: screen) == run && screen.place.open == .work(.month))
    }

    @Test
    func `it stays open when the strip turns round before the figures do`() {
        var screen = screen(.work(.month))
        for (step, moment) in [(Step.move(1), start + 1), (.move(-1), start + 1.05)] {
            screen.take(step, at: moment)
            #expect(title(on: screen, at: moment) == run)
        }
        #expect(title(on: screen) == run)
    }

    @Test
    func `on the way to another period it opens in the one that is still on show`() {
        var screen = screen(.work(.month))
        screen.take(.move(1), at: start + 1)
        screen.take(.title(EventTitle("Ride")), at: start + 1.05)
        #expect(title(on: screen, at: start + 1.05) == EventTitle("Ride"))
        #expect(title(on: screen) == nil)
        // The strip passes October, in which the title has been open.
        screen.take(.move(-2), at: start + 9)
        let moments = (0...100).map { start + 9 + Double($0) / 100 }
        #expect(moments.contains { screen.day(at: $0).month == Self.today.month })
        #expect(moments.allSatisfy { title(on: screen, at: $0) == nil })
    }

    @Test
    func `it does not come back with a year that shares the week of today`() {
        var screen = Screen.on(Day(2, 1, 2_027))
        let steps = [Step.tap(.work(.year)), .move(-1), .title(run), .today, .move(-1)]
        for (count, step) in steps.enumerated() { screen.take(step, at: start + Double(count)) }
        #expect(screen.place.period(.year) == Period(.year, containing: Day(1, 1, 2_026)))
        #expect(title(on: screen) == nil)
    }

    @Test
    func `it is open again after the settings, unless these lead to another period`() {
        var screen = screen(.other(Self.training, .month))
        screen.take(.tap(.settings(nil)), at: start)
        screen.take(.back, at: start)
        #expect(title(on: screen) == run)
        var earlier = Screen.on(Self.today)
        let steps = [Step.tap(.work(.month)), .move(-1), .title(run), .tap(.settings(nil))]
        for (count, step) in steps.enumerated() { earlier.take(step, at: start + Double(count)) }
        #expect(title(on: earlier) == run)
        earlier.take(.back, at: start + 9)
        #expect(earlier.place.open == .work(.month) && title(on: earlier) == nil)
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
