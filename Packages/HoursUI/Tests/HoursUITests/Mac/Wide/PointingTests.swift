import Foundation
import HoursCore
import Testing

@testable import HoursScreen
@testable import HoursUI

@MainActor
@Suite("What a pointer reads in a wide window", .timeLimit(.minutes(1)))
struct PointingTests {
    private let test: TestSession

    private var session: Session { test.session }
    /// The event that is read above the strip now, or nil.
    private var event: EventReading? { session.pointing.events.reading(at: test.clock.now) }
    /// The label above the weeks, as it is drawn now.
    private var label: [Mark] {
        session.picture.read(by: session.pointing.strip, at: test.clock.now)
            .label(
                on: session.screen.scale(at: test.clock.now),
                width: session.widths.width(of:in:),
            )
    }

    init() async throws {
        test = try TestSession()
        await test.follow()
    }

    /// Returns a spot in the middle of a week so many weeks after the one that is read.
    private func spot(_ weeks: Int) -> Spot {
        let scale = session.screen.scale(at: test.clock.now)
        return Spot(left: scale.middle(of: Int(test.week) + weeks), top: 60)
    }

    /// Returns two events of the week on show.
    private func events() throws -> (DayEvent, DayEvent) {
        let week = try test.drawing()
        let all = week.rows.flatMap { row in
            stride(from: row.box.left, to: row.box.right, by: 4)
                .compactMap { week.event(at: Spot(left: $0, top: row.box.top + 8)) }
        }
        let first = try #require(all.first)
        return (first, try #require(all.first { $0 != first }))
    }

    @Test(arguments: WideWindow.allCases)
    func `a week below the pointer gets a label, which goes with the pointer`(window: WideWindow) {
        window.open(test)
        let place = session.screen.place
        #expect(label.isEmpty)
        session.point(at: spot(-1))
        // It takes its time, but nothing else on the screen moves for it.
        #expect(session.isMoving && session.isAtRest)
        test.rest()
        #expect(!label.isEmpty)
        session.point(at: nil as Spot?)
        test.rest()
        #expect(label.isEmpty && session.screen.place == place)
    }

    @Test
    func `the week in the glass has no label, because the figures tell of it`() {
        WideWindow.page.open(test)
        session.point(at: spot(0))
        test.rest()
        #expect(label.isEmpty)
    }

    @Test
    func `a button that is held hides the label, but no event`() throws {
        WideWindow.page.open(test)
        let (passed, _) = try events()
        session.point(at: spot(-1))
        session.point(at: passed)
        test.rest()
        #expect(!label.isEmpty)
        session.press(true)
        test.rest()
        #expect(label.isEmpty && event == EventReading(passed, seen: 1))
        session.press(false)
        test.rest()
        #expect(!label.isEmpty)
    }

    @Test
    func `it reads nothing while the weeks move, and again once they rest`() async {
        WideWindow.page.open(test)
        session.point(at: spot(-1))
        test.rest()
        session.take(.visit(week: Int(test.week) + 1))
        // The label goes while the weeks are still on their way.
        let gone = session.pointing.strip.restsFrom(at: test.clock.now)
        test.clock.go(on: gone.timeIntervalSince(test.clock.now))
        #expect(label.isEmpty && session.restsFrom > test.clock.now)
        test.rest()
        let waiting = Task { await session.waitForRest() }
        while session.pointing.strip.restsFrom(at: test.clock.now) <= test.clock.now {
            await Task.yield()
        }
        #expect(session.isMoving && session.isAtRest)
        test.rest()
        #expect(!label.isEmpty)
        await waiting.value
        #expect(!session.isMoving)
    }

    @Test(arguments: WideWindow.allCases)
    func `an event is read below the pointer, and the one that was clicked comes back`(
        window: WideWindow
    ) throws {
        window.open(test)
        let (clicked, passed) = try events()
        session.point(at: passed)
        test.rest()
        #expect(event == EventReading(passed, seen: 1) && session.screen.place.event == nil)
        test.finish(.event(clicked))
        #expect(event == EventReading(passed, seen: 1) && session.screen.place.event == clicked)
        session.point(at: nil as DayEvent?)
        test.rest()
        #expect(event == EventReading(clicked, seen: 1))
    }
}
