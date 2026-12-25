import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The sheet with the events of a day")
struct DayLayerTests {
    /// Draws the sheet on a black screen, so that everything below it is seen as black.
    private static func drawing(of test: TestSession, on ground: Color = .black) throws -> Drawing {
        let layer = DayLayer(day: try test.openDay(), marks: try test.drawing().marks) { step in
            Issue.record("Nobody has asked for \(step).")
        }
        return Drawing(of: layer, on: ground, width: 440, height: 860)
    }

    /// Returns a box around what stands in a line of the events.
    private static func box(from left: Double, to right: Double, _ foot: Double) -> CGRect {
        CGRect(x: left, y: foot - 9, width: right - left, height: 9)
    }

    @Test
    func `nothing is drawn while no day is open`() async throws {
        let test = try await TestSession.office("Review", and: 2)
        let drawing = try Self.drawing(of: test, on: .white)
        #expect(!drawing.isPainted(from: 0, to: 440))
    }

    @Test
    func `the sheet lies above the days, and what it covers in part is not seen`() async throws {
        let test = try TestSession()
        await test.follow()
        test.finish(.tap(.hours(.week)))
        try test.touch(.tuesday)
        let day = try #require(try test.openDay())
        let drawing = try Self.drawing(of: test)
        let frame = CGRect(day.sheet.frame)
        #expect(drawing.brightness(Int(frame.minX) + 4, Int(frame.midY)) == 255)
        // The corners are round, and beside the sheet nothing is touched.
        #expect(drawing.brightness(Int(frame.minX), Int(frame.minY)) == 0)
        #expect(drawing.brightness(Int(frame.midX), Int(frame.minY) - 3) == 0)
        // Of the last day only the head is below the sheet, and still all of it is gone.
        let last = try #require(day.covered.last).box
        #expect(last.maxY > frame.maxY + 40)
        let below = Int(frame.maxY) + 2..<Int(last.maxY) - 1
        #expect(below.allSatisfy { (240...250).contains(drawing.brightness(220, $0)) })
        #expect(drawing.brightness(220, Int(last.maxY) + 2) == 0)
    }

    @Test
    func `titles stand on the left and times end on the right`() async throws {
        let test = try await TestSession.office("Review", and: 2)
        try test.touch(.wednesday)
        let day = try #require(try test.openDay())
        let (drawing, events) = (try Self.drawing(of: test), CGRect(day.sheet.events))
        for row in 0..<2 {
            let foot = events.minY + (Double(row) + 0.5) * 21 + 4.6
            #expect(drawing.isPainted(in: Self.box(from: events.minX, to: events.minX + 9, foot)))
            #expect(drawing.isPainted(in: Self.box(from: events.maxX - 7, to: events.maxX, foot)))
            let right = Self.box(from: events.maxX + 1, to: events.maxX + 10, foot)
            #expect(!drawing.isPainted(in: right))
            let middle = Self.box(from: events.midX - 20, to: events.midX + 20, foot)
            #expect(!drawing.isPainted(in: middle))
        }
    }

    @Test
    func `the row of the day stands on its sheet as it was`() async throws {
        let test = try await TestSession.office("Review", and: 2)
        let week = Drawing(of: try test.homeView(), on: .white, width: 440, height: 860)
        try test.touch(.wednesday)
        let (day, drawing) = (
            try #require(try test.openDay()), try Self.drawing(of: test, on: .white),
        )
        let row = CGRect(day.place.box).insetBy(dx: 14, dy: 6)
        // The lines of the hours go on beside the sheet, but not on it.
        let head = CGRect(x: 90, y: day.place.box.top + 5, width: 290, height: 2)
        #expect(drawing.contents(of: head).allSatisfy { $0 == 255 })
        #expect(week.contents(of: head).contains { $0 < 250 })
        let isPainted = drawing.contents(of: row).map { $0 < 120 }
        #expect(isPainted == week.contents(of: row).map { $0 < 120 } && isPainted.contains(true))
    }

    @Test
    func `the sheet comes out of its row and goes back there`() {
        let (row, sheet) = (
            CGRect(x: 8, y: 50, width: 84, height: 20), CGRect(x: 8, y: 20, width: 84, height: 50),
        )
        let transition = SheetTransition(row: row, sheet: sheet)
        func drawing(_ phase: TransitionPhase) -> Drawing {
            Drawing(of: transition.apply(content: Color.black, phase: phase), on: .white)
        }
        for phase in [TransitionPhase.willAppear, .didDisappear] {
            let small = drawing(phase)
            #expect(small.isPainted(50, 60) && !small.isPainted(50, 45))
        }
        let whole = drawing(.identity)
        #expect(whole.isPainted(50, 25) && whole.isPainted(50, 60) && !whole.isPainted(50, 15))
        #expect(!whole.isPainted(8, 20))
    }
}
