import CoreGraphics
import Foundation
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The titles of a calendar one below the other")
struct TitleRowsTests {
    nonisolated private static let long =
        "Table tennis against the club of the neighbouring village and its band"

    /// Draws the titles that are open now, from the top of their space on.
    private static func drawing(of test: TestSession) throws -> Drawing {
        let events = try test.events()
        let rows = TitleRows(
            events: events,
            watch: RowWatch(),
            foot: .infinity,
            measures: test.measures,
            widths: test.session.widths,
            animation: nil,
        ) { step in
            Issue.record("Nobody has asked for \(step).")
        }
        let height = Int(events.grid.space.height)
        return Drawing(of: rows, on: .white, width: 440, height: height)
    }

    /// Returns a box around what stands on the foot of a line.
    private static func box(
        from left: Double,
        to right: Double,
        _ foot: Double,
    ) -> CGRect {
        CGRect(x: left, y: foot - 11, width: right - left, height: 11)
    }

    /// Returns how much is seen of the first three rows.
    private static func strengths(of test: TestSession) -> [Double] {
        (0..<3).map(test.measures.strengthOfEvent)
    }

    @Test
    func `the weekday and the date stand in the first row of a day only`() async throws {
        let source = OfficeSource(clubs: 1)
        let evening = TestClock(.wednesday, hour: 19).now
        for time in [evening, evening + 86_400] { source.createMatch("Match", at: time) }
        let test = try TestSession(source: source) { OfficeSource.choose(in: &$0) }
        await test.follow { !$0.picture.isEmpty }
        test.finish(try #require(try test.figures().others?.all.first).step)
        let (grid, drawing) = (try test.events().grid, try Self.drawing(of: test))
        let (left, right) = (grid.space.left, grid.space.right)
        for (row, isFirst) in [(1, true), (2, false), (3, true)] {
            let foot = Double(row) * grid.row + grid.foot
            let weekday = Self.box(from: left, to: left + 20, foot)
            let date = Self.box(from: grid.dates - 14, to: grid.dates, foot)
            #expect(drawing.isPainted(in: weekday) == isFirst)
            #expect(drawing.isPainted(in: date) == isFirst)
            #expect(drawing.isPainted(in: Self.box(from: right - 30, to: right, foot)))
            // Nothing goes over the edges of the columns.
            #expect(!drawing.isPainted(in: Self.box(from: grid.dates + 1, to: right - 100, foot)))
            #expect(!drawing.isPainted(in: Self.box(from: right + 1, to: 440, foot)))
        }
    }

    @Test
    func `a hairline lies above each title and none between its events`() async throws {
        let test = try await TestSession.club(with: ["Training": [1, 2]], in: .week)
        test.finish(title: "Training")
        let (grid, drawing) = (try test.events().grid, try Self.drawing(of: test))
        let line = { (row: Int) in drawing.brightness(220, Int(Double(row) * grid.row)) < 250 }
        #expect((0..<4).map(line) == [true, false, false, true])
    }

    @Test
    func `a name that wraps makes its row higher and leaves the next one its place`()
        async throws
    {
        let test = try await TestSession.club(with: [Self.long: [1, 2]], in: .week)
        let (grid, drawing) = (try test.events().grid, try Self.drawing(of: test))
        let counts = try test.plan().counts
        #expect(counts == [2, 1])
        let (left, right) = (grid.space.left, grid.space.right)
        for foot in [grid.foot, grid.foot + grid.line, grid.height(ofRow: 2) + grid.foot] {
            #expect(drawing.isPainted(in: Self.box(from: left, to: left + 30, foot)))
        }
        // The hours stand beside the first line.
        #expect(drawing.isPainted(in: Self.box(from: right - 8, to: right, grid.foot)))
        let second = grid.foot + grid.line
        #expect(!drawing.isPainted(in: Self.box(from: right - 8, to: right, second)))
    }

    @Test(arguments: [("Party", 1), (long, 2)])
    func `an open title has the sign behind its last line instead of its day`(
        title: String,
        lines: Int,
    ) async throws {
        let test = try await TestSession.club(with: [title: [1]], in: .week)
        let row = try #require(try test.titles().firstIndex { $0.name == title })
        let grid = try test.events().grid
        let foot = Double(row) * grid.row + grid.foot
        let last = foot + Double(lines - 1) * grid.line
        let shape = try test.events().shape(of: test.titles()[row], text: 1, test.session.widths)
        #expect(shape.lines == lines)
        let day = Self.box(from: shape.day - 40, to: shape.day, foot)
        let closed = try Self.drawing(of: test)
        test.finish(title: title)
        let opened = try Self.drawing(of: test)
        #expect(closed.isPainted(in: day) && !opened.isPainted(in: day))
        // The sign is all that the last line has more than before, except for the day.
        let end = { (drawing: Drawing, right: Double) in
            (Int(grid.space.left)..<Int(right))
                .last { column in
                    let edge = Double(column)
                    return drawing.isPainted(in: Self.box(from: edge, to: edge + 1, last))
                }
        }
        let name = try #require(end(closed, shape.name))
        let sign = try #require(end(opened, shape.day))
        #expect((15...21).contains(sign - name))
    }

    @Test
    func `the only title has no sign, because nothing closes it`() async throws {
        let test = try await TestSession.club(playing: [1], in: .week)
        let (grid, drawing) = (try test.events().grid, try Self.drawing(of: test))
        let name = test.session.widths.width(of: "Match", size: 15, weight: .regular)
        let behind = Self.box(from: grid.space.left + name + 1, to: 300, grid.foot)
        #expect(!drawing.isPainted(in: behind))
    }

    @Test
    func `a week without events says so`() async throws {
        let test = try await TestSession.club(playing: [], in: .week)
        test.finish(.move(1))
        let (grid, drawing) = (try test.events().grid, try Self.drawing(of: test))
        let left = grid.space.left
        #expect(drawing.isPainted(in: Self.box(from: left, to: left + 60, grid.foot)))
        #expect(drawing.foot < Int(grid.row))
    }

    @Test
    func `the rows come one after another and fall into their places`() async throws {
        let test = try await TestSession.club(playing: [1, 2], in: .week)
        let step = try #require(test.session.screen.place.open.map { Step.tap($0) })
        test.finish(step)
        #expect(Self.strengths(of: test) == [0, 0, 0])
        test.session.take(step)
        var last = [0.0, 0, 0]
        for _ in 0..<12 {
            test.clock.go(on: 0.04)
            let strengths = Self.strengths(of: test)
            #expect(strengths == strengths.sorted(by: >))
            #expect(zip(last, strengths).allSatisfy { $0 <= $1 })
            last = strengths
        }
        test.rest()
        #expect(Self.strengths(of: test) == [1, 1, 1])
    }

    @Test
    func `a row has its part of the way, up to the seventh`() async throws {
        let test = try await TestSession.club(playing: [1, 2], in: .week)
        let step = try #require(test.session.screen.place.open.map { Step.tap($0) })
        test.finish(step)
        test.session.take(step)
        for _ in 0..<40 {
            test.clock.go(on: 0.01)
            let (measures, way) = (test.measures, test.measures.events)
            for (row, start) in [
                (0, 0.3), (1, 0.35), (5, 0.55), (6, 0.6), (7, 0.6), (40, 0.6),
            ] {
                let strength = min(max((way - start) / 0.32, 0), 1)
                #expect(abs(measures.strengthOfEvent(row) - strength) < 0.001)
            }
            // The line of the calendars comes last when a list stood in its place.
            let line = min(max((way - 0.6) / 0.3, 0), 1)
            #expect(abs(measures.strengthOfLineAfterList - line) < 0.001)
        }
    }

    @Test
    func `a row falls eight points into its place`() {
        let heads = [0.5, 0.75, 1]
            .map { strength in
                let row = Color.black.frame(height: 10).padding(.top, 20)
                let drawing = Drawing(of: row.modifier(EventFall(strength: strength)), on: .white)
                return (0..<drawing.height).first { drawing.brightness(50, $0) < 250 }
            }
        #expect(heads == [16, 18, 20])
    }
}
