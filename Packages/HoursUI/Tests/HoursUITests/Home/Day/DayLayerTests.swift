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
        let test = try await TestSession.opened()
        let room = Room(size: Size(width: 440, height: 700), text: 1, density: 2)
        test.session.adapt(to: room, reducesMotion: false)
        test.rest()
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
        #expect(last.maxY > frame.maxY + 30)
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
        let now = try #require(try test.placeOfNow())
        let (top, end) = (day.place.box.top + 5, 380.0)
        // The lines of the hours go on beside the sheet, but not on it.
        let besides = CGRect(x: now + 3, y: top, width: end - now - 3, height: 2)
        #expect(drawing.contents(of: besides).allSatisfy { $0 == 255 })
        #expect(week.contents(of: besides).contains { $0 < 250 })
        // The line at the time that it is belongs to the day, so it stands on the sheet too.
        let line = CGRect(x: now - 1, y: top, width: 2, height: 2)
        #expect(drawing.contents(of: line).contains { $0 < 200 })
        let isPainted = drawing.contents(of: row).map { $0 < 120 }
        #expect(isPainted == week.contents(of: row).map { $0 < 120 } && isPainted.contains(true))
    }

    @Test
    func `where the events go on, they dissolve at the foot of the sheet`() async throws {
        let test = try await TestSession.office("Review", and: 14)
        try test.touch(.wednesday)
        let day = try #require(try test.openDay())
        let size = CGRect(day.sheet.events).size
        let drawing = try Drawing(inWindow: SheetEvents(day: day), on: .white, size)
        let rows = (0..<drawing.height).map { drawing.contents(of: $0).min() ?? 255 }
        let foot = rows.suffix(9)
        // The darkest point of a row gets brighter from each to the next, until it is gone.
        #expect(Array(foot) == foot.sorted())
        #expect(foot.first.map { $0 > 100 } == true && foot.last.map { $0 > 230 } == true)
        #expect((rows.dropLast(14).min() ?? 255) < 50)
    }

    @Test
    func `the hairline around the sheet is seen in the dark`() {
        let sheet = Drawing(
            of: SheetGround().environment(\.palette, TonePalette(.dark, .standard)),
            on: .black,
        )
        #expect(sheet.brightness(0, 50) > sheet.brightness(50, 50))
        #expect(
            sheet.brightness(50, 50) > 0 && sheet.brightness(50, 99) == sheet.brightness(0, 50)
        )
    }

    @Test
    func `the home screen shows the sheet, and only what is seen takes a finger`() async throws {
        let test = try await TestSession.opened()
        let days = try test.boxes().filter { if case .day = $0.id { true } else { false } }
        try test.touch(.tuesday)
        let day = try #require(try test.openDay())
        let left = try test.boxes().filter { if case .day = $0.id { true } else { false } }
        // The sheet covers two days and lies on the air of the last one, which stays.
        #expect(days.count == 5 && left.map(\.id) == [0, 1, 4].map { days[$0].id })
        let whole = Drawing(of: try test.homeView(), on: .black, width: 440, height: 860)
        let frame = CGRect(day.sheet.frame)
        #expect(whole.brightness(Int(frame.minX) + 4, Int(frame.midY)) == 255)
        let last = try #require(left.last).box
        #expect(last.minY < frame.maxY && whole.brightness(220, Int(last.maxY) - 4) == 0)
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
        let small = drawing(.willAppear)
        #expect(small.isPainted(50, 60) && !small.isPainted(50, 45))
        // The row below it can have left meanwhile, so nothing of the sheet stays.
        #expect(!drawing(.didDisappear).isPainted(from: 0, to: 100))
        let whole = drawing(.identity)
        #expect(whole.isPainted(50, 25) && whole.isPainted(50, 60) && !whole.isPainted(50, 15))
        #expect(!whole.isPainted(8, 20))
    }
}
