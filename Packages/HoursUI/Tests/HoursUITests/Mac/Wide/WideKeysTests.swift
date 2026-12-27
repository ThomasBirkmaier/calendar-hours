import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("Days that always stand, below the keys and below a click")
struct WideKeysTests {
    private let test: TestSession

    init() async throws {
        test = try TestSession()
        await test.follow()
    }

    /// Returns the events in the middle of the rows that are drawn now, with a place of each.
    private func events() throws -> [(CGPoint, DayEvent)] {
        let week = try test.drawing()
        return week.rows.flatMap { row in
            stride(from: row.box.left, to: row.box.right, by: 10)
                .compactMap { left in
                    let place = CGPoint(x: left, y: row.box.top + row.box.height / 2)
                    return week.event(at: Spot(left: place.x, top: place.y)).map { (place, $0) }
                }
        }
    }

    /// Returns what a click at a place means now.
    private func event(at place: CGPoint) throws -> DayEvent? {
        let week = try test.drawing()
        let clicks = EventClicks(
            week: week,
            days: test.session.days(in: week),
            take: { Issue.record("Nobody has asked for \($0).") },
            point: { Issue.record("No pointer lies on \(String(describing: $0)).") },
        )
        return clicks.event(at: Spot(left: place.x, top: place.y))
    }

    @Test(arguments: WideWindow.allCases)
    func `the days are one stop, where a key reads one event after the other`(
        window: WideWindow
    ) throws {
        window.open(test)
        let session = test.session
        let rows = session.seenDays(density: 1)
        #expect(rows.map(\.id) == (try test.drawing()).rows.map(\.id) && rows.count == 5)
        let day = try #require(try events().first?.1.day)
        session.press(on: day)
        test.rest()
        let first = try #require(session.screen.place.event)
        #expect(first.day == day)
        session.press(on: day)
        test.rest()
        #expect(session.screen.place.event != first)
        #expect(session.screen.place.event?.day ?? day == day)
        #expect(session.seenDays(density: 1).map(\.id) == rows.map(\.id))
    }

    @Test
    func `in the opened week of a column the same key opens the events of a day`() throws {
        test.finish(.tap(.hours(.week)))
        let day = try #require(test.session.seenDays(density: 1).first?.id)
        test.session.press(on: day)
        #expect(test.session.screen.place.shownDay == day)
        test.session.press(on: day)
        #expect(test.session.screen.place.shownDay == nil)
        // A day of another week is none of its rows.
        test.session.press(on: day.advanced(by: 7))
        #expect(test.session.screen.place.shownDay == nil)
    }

    @Test(arguments: WideWindow.allCases)
    func `a click means no event of a week that only passes`(window: WideWindow) throws {
        window.open(test)
        let (place, resting) = try #require(try events().first)
        #expect(try event(at: place) == resting)
        #expect(try event(at: CGPoint(x: 1, y: 1)) == nil)
        let goal = resting.day.advanced(by: 7 * 12)
        let week = Period(.week, containing: goal)
        test.session.take(.hours(goal))
        var passing = 0
        while test.session.restsFrom > test.clock.now {
            for (spot, passed) in try events() where !week.days.contains(passed.day) {
                passing += 1
                #expect(try event(at: spot) == nil)
            }
            test.clock.go(on: 0.1)
        }
        #expect(passing > 0)
        #expect(try events().allSatisfy { try event(at: $0.0) == $0.1 })
    }

    @Test
    func `the hours of the week and its days stand for each other when one goes`() {
        let hours = { (unit: Period.Unit) in ContentStop.button(.step(.tap(.hours(unit)))) }
        let rate = { (unit: Period.Unit) in ContentStop.button(.step(.tap(.attendance(unit)))) }
        #expect(hours(.week).heirs == [hours(.week), .days, .strip])
        #expect(ContentStop.days.heirs == [.days, hours(.week), .strip])
        #expect(rate(.week).heirs == [rate(.week), hours(.week), .days, .strip])
        #expect(rate(.year).heirs == [rate(.year), hours(.year), .strip])
        #expect(ContentStop.button(nil).heirs == [.button(nil), .strip])
        #expect(ContentStop.strip.heirs == [.strip])
    }

    @Test
    func `only a name that is cut is told while the pointer rests on it`() {
        let name = WholeName(name: "Club of all who sing and play")
        let width = Drawing.width(of: Text(verbatim: name.name).font(.system(size: 15)))
        #expect(!name.isCut(at: width) && name.isCut(at: width - 2))
        #expect(!name.isCut(at: .infinity))
    }
}
