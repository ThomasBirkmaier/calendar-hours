import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The titles that the list makes")
struct MadeTitlesTests {
    private static let long =
        "Table tennis against the club of the neighbouring village and its band"

    /// Opens a month with 7 trips, a dinner on 3 days, and a training on 13 days, which is first.
    private static func month() async throws -> TestSession {
        let trips = Dictionary(uniqueKeysWithValues: (1...7).map { ("Trip \($0)", [$0]) })
        let more = ["Dinner": Array(1...3), "Training": Array(0...12), long: [1, 2]]
        return try await TestSession.club(with: trips.merging(more) { $1 }, in: .month)
    }

    /// Opens a year with 60 trips on a day each, a match, and a training on some more days.
    private static func trips(training days: Int = 0) async throws -> TestSession {
        var events = Dictionary(uniqueKeysWithValues: (1...60).map { ("Trip \($0)", [$0]) })
        if days > 0 { events["Training"] = Array(1...days) }
        return try await TestSession.club(with: events, in: .year)
    }

    @Test
    func `each title is drawn where it says that it stands, also below open ones`() async throws {
        let test = try await Self.month()
        for open in ["Training", "Dinner", Self.long, "Trip 3"] {
            test.finish(title: open)
            let titles = try test.made()
            #expect(titles.rows.count == 11)
            let rows = TitleRows(
                events: try test.events(),
                watch: RowWatch(),
                foot: .infinity,
                measures: test.measures,
                widths: test.session.widths,
                animation: nil,
            ) { step in
                Issue.record("Nobody has asked for \(step).")
            }
            let drawing = Drawing(of: rows, on: .white, width: 440, height: 1_000)
            let lines = (1..<1_000)
                .filter { drawing.brightness(230, $0) < 250 && drawing.brightness(300, $0) < 250 }
            #expect(titles.rows.dropFirst().allSatisfy { lines.contains(Int($0.top)) })
            let last = try #require(titles.rows.last)
            #expect(abs(titles.height - last.top - titles.grid.row) < 0.001)
            #expect(drawing.foot > Int(last.top) && drawing.foot < Int(titles.height))
        }
    }

    @Test
    func `it makes only the titles near what is seen, and knows how high all are`() async throws {
        let test = try await Self.trips()
        let grid = try test.events().grid
        let (row, space) = (grid.row, grid.whole)
        let count = Int(space / row)
        for above in [0, 10, 61 - count] {
            let made = try test.made(near: above)
            #expect(made.rows.map(\.number).contains(Array(above..<above + count)))
            #expect(made.rows.count <= 2 * count + 4 + 2 * EventDesign.ready)
            #expect(made.rows.allSatisfy { $0.top == Double($0.number) * row })
            #expect(made.height == 61 * row && made.top == nil && made.events == nil)
        }
        // On the way from one place to another both have their rows.
        let both = try test.made(near: 0, 50).rows.map(\.number)
        #expect(both.contains(0) && both.contains(50) && !both.contains(30))
    }

    @Test
    func `the titles below an open one are made, however many events it has`() async throws {
        let test = try await Self.trips(training: 100)
        let row = try test.events().grid.row
        let closed = try test.made().rows.map(\.id)
        test.finish(title: "Training")
        let opened = try test.made()
        // They are there when they begin to give way, though they end far below.
        #expect(opened.rows.map(\.id) == closed)
        #expect(opened.rows[1].top == 101 * row && opened.rows[1].number == 101)
        #expect(opened.top == 0 && opened.events == row...(101 * row))
        #expect(opened.height == 162 * row)
        // In the middle of the events the list is as if it stood below their title.
        let passed = [0, 0.5, 1, 50, 101, 130.5].map { opened.rowsPassed(at: $0 * row) }
        #expect(passed == [0, 0, 1, 1, 1, 30])
    }

    @Test
    func `the place of an open title is known wherever the list is`() async throws {
        let test = try await Self.trips()
        let row = try test.events().grid.row
        test.finish(title: try test.titles()[40].name)
        let made = try test.made()
        #expect(made.top == 40 * row && made.events == (41 * row)...(42 * row))
        #expect(made.height == 62 * row && !made.rows.map(\.title.isOpen).contains(true))
        let passed = made.rowsPassed(at: made.offset(from: 0, below: 0))
        #expect(try test.made(near: passed).rows.map(\.title.isOpen).contains(true))
    }

    @Test
    func `the list goes only as far as needed to show a title with its events`() async throws {
        let test = try await Self.month()
        let names = try test.titles().map(\.name)
        #expect(names.first == "Training" && names.contains("Dinner"))
        let (grid, closed) = (try test.events().grid, try test.made().height)
        let (row, room) = (grid.row, grid.whole)
        // Opens or closes a title in a list that has been scrolled.
        func offset(of title: String, from offset: Double) throws -> Double {
            test.finish(title: title)
            return try test.made().offset(from: offset, below: 0)
        }
        // The first one has more events than fit, so its title goes to the top.
        #expect(try offset(of: "Training", from: 50) == 0)
        // Of the last one everything is seen with its one event, as far down as the list goes.
        let last = try #require(names.last)
        #expect(try abs(offset(of: last, from: 0) - (closed + row - room)) < 0.001)
        // Nothing moves when all of it is seen already.
        #expect(try offset(of: "Dinner", from: 10) == 10)
        // The end of the list never lies above the end of its space.
        #expect(
            try abs(offset(of: "Dinner", from: closed + 3 * row - room) - closed + room) < 0.001
        )
        // A name above the list leaves less room.
        test.finish(title: last)
        let named = try test.made().offset(from: 0, below: 1)
        #expect(abs(named - (closed + 2 * row - room)) < 0.001)
    }
}
