import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The titles in the list for large text")
struct TitlesInListTests {
    /// Draws the group of the other calendars as it is now, as high as it is.
    private static func drawing(of test: TestSession) throws -> Drawing {
        let figures = try test.figures()
        let group = OthersGroup(
            others: try #require(figures.others),
            opened: figures.opened,
        ) { tap in
            Issue.record("Nobody has asked for \(tap).")
        }
        // Without a list that scrolls, its rows would spread over the whole picture.
        let stack = VStack(alignment: .leading, spacing: 0) { group }
            .fixedSize(horizontal: false, vertical: true)
        return Drawing(of: stack, on: .white, width: 390, height: 1_200)
    }

    @Test
    func `a calendar shows its titles, and the open one its days`() async throws {
        let test = try await TestSession.club(with: ["Training": [1, 2]], in: .week)
        let calendar = try #require(test.session.screen.place.open)
        let closed = try Self.drawing(of: test).foot
        test.finish(title: "Training")
        let opened = try Self.drawing(of: test).foot
        // Two days come out, each with its name and the times of its event.
        #expect(opened > closed + 4 * 14)
        test.finish(title: "Training")
        #expect(try Self.drawing(of: test).foot == closed)
        test.finish(.tap(calendar))
        // Each title is a row for a finger.
        #expect(try Self.drawing(of: test).foot <= closed - 2 * 44)
    }

    @Test
    func `the only title shows its events without a tap`() async throws {
        let test = try await TestSession.club(playing: [1, 2], in: .week)
        let page = try test.events().page
        let rows = CalendarRows(page: page) { tap in
            Issue.record("Nobody has asked for \(tap).")
        }
        let view = rows.fixedSize(horizontal: false, vertical: true)
        let drawing = Drawing(of: view, on: .white, width: 390, height: 600)
        // Its row, and three days with a name and a time.
        #expect(drawing.feet(from: 0, to: 200).count == 1 + 3 * 2)
    }

    @Test
    func `the work is the first row while a month is open, also alone`() async throws {
        let source = OfficeSource()
        for (title, hour) in [("Focus", 10), ("Review", 12)] {
            source.createWork(title, at: TestClock(.wednesday, hour: hour).now)
        }
        let test = try TestSession(source: source) { OfficeSource.choose(in: &$0) }
        await test.follow { !$0.picture.isEmpty }
        test.rest()
        #expect(try test.figures().others == nil)
        test.finish(.tap(.hours(.month)))
        // The name of the month and the word.
        let closed = try Self.drawing(of: test)
        #expect(closed.feet(from: 0, to: 390).count == 2)
        let work = try #require(try test.figures().others?.work)
        test.finish(work.step)
        #expect(try Self.drawing(of: test).foot >= closed.foot + 2 * 44)
    }
}
