import CoreGraphics
import Foundation
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The events of a calendar day by day")
struct EventDaysTests {
    private static let long = "Table tennis against the club of the neighbouring village"

    /// Draws the events that are open now, from the top of their space on.
    private static func drawing(of test: TestSession) throws -> Drawing {
        let events = try test.events()
        let days = EventDays(
            events: events,
            plan: try test.plan(),
            measures: test.measures,
            widths: test.session.widths,
        )
        let height = Int(events.grid.space.height)
        return Drawing(of: VStack(spacing: 0) { days }, on: .white, width: 440, height: height)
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
        source.createMatch("Dinner", at: evening)
        source.createMatch("Match", at: evening + 86_400)
        let test = try TestSession(source: source) { OfficeSource.choose(in: &$0) }
        await test.follow { !$0.picture.isEmpty }
        test.finish(try #require(try test.figures().others?.all.first).step)
        let (grid, drawing) = (try test.events().grid, try Self.drawing(of: test))
        let right = grid.space.left + grid.space.width
        for (row, isFirst) in [(0, true), (1, false), (2, true)] {
            let foot = Double(row) * grid.row + 22
            let weekday = Self.box(from: grid.space.left, to: grid.space.left + 20, foot)
            let date = Self.box(from: grid.dates - 14, to: grid.dates, foot)
            #expect(drawing.isPainted(in: weekday) == isFirst)
            #expect(drawing.isPainted(in: date) == isFirst)
            let title = Self.box(from: grid.titles, to: grid.titles + 30, foot)
            #expect(drawing.isPainted(in: title))
            #expect(drawing.isPainted(in: Self.box(from: right - 30, to: right, foot)))
            // Nothing goes over the edges of the columns.
            #expect(!drawing.isPainted(in: Self.box(from: grid.dates + 1, to: grid.titles, foot)))
            #expect(!drawing.isPainted(in: Self.box(from: right + 1, to: 440, foot)))
        }
    }

    @Test
    func `a hairline lies above each day and none between the events of one`() async throws {
        let test = try await TestSession.club(playing: [0, 1], in: .week)
        let (grid, drawing) = (try test.events().grid, try Self.drawing(of: test))
        let line = { (row: Int) in
            drawing.brightness(Int(grid.titles) - 4, Int(Double(row) * grid.row)) < 250
        }
        #expect([0, 1, 2].map(line) == [true, false, true])
    }

    @Test
    func `a title that wraps makes its row higher and leaves the next one its place`()
        async throws
    {
        let test = try await TestSession.club(playing: [1], in: .week, Self.long)
        let (events, drawing) = (try test.events(), try Self.drawing(of: test))
        let counts = try test.plan().counts
        #expect(counts.count == 2 && counts[0] == 1 && counts[1] > 1)
        let first = events.grid.row + 22
        for line in 0..<counts[1] {
            let foot = first + Double(line) * events.grid.line
            let title = Self.box(from: events.grid.titles, to: events.grid.titles + 30, foot)
            #expect(drawing.isPainted(in: title))
        }
        // The times stand beside the first line.
        let right = events.grid.space.left + events.grid.space.width
        #expect(drawing.isPainted(in: Self.box(from: right - 30, to: right, first)))
        let second = first + events.grid.line
        #expect(!drawing.isPainted(in: Self.box(from: right - 30, to: right, second)))
        let foot = first + Double(counts[1]) * events.grid.line
        let below = Self.box(from: events.grid.titles, to: 440, foot)
        #expect(!drawing.isPainted(in: below))
    }

    @Test
    func `a week without events says so`() async throws {
        let test = try await TestSession.club(playing: [], in: .week)
        test.finish(.move(1))
        let (grid, drawing) = (try test.events().grid, try Self.drawing(of: test))
        #expect(drawing.isPainted(in: Self.box(from: grid.space.left, to: grid.titles, 22)))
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
