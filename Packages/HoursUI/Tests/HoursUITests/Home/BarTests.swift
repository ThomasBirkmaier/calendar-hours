import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The bars above the strip")
struct BarTests {
    private static let grid = PixelGrid(density: 1)
    /// The middle of a bar that fills the whole area.
    private static let middle = 50

    @Test
    func `the days on site fill their part of the line up to the goal and beyond`() {
        let bar = RateBar(part: 0.4, goal: 0.6, thickness: 4, grid: Self.grid)
        let drawing = Drawing(of: bar, on: .white)
        // The bar is thick up to its end, and only the fine line goes on.
        #expect([48, 51].allSatisfy { drawing.isPainted(20, $0) })
        #expect([48, 51].allSatisfy { !drawing.isPainted(70, $0) })
        #expect([49, 50].contains { drawing.isPainted(99, $0) })
        // The notches stand above and below, and leave the bar free.
        #expect(drawing.isPainted(from: 59, to: 62))
        #expect([44, 45].contains { drawing.isPainted(60, $0) })
        #expect([54, 55].contains { drawing.isPainted(60, $0) })
        #expect(!drawing.isPainted(60, 47) && !drawing.isPainted(60, 52))
    }

    @Test
    func `without a goal nothing stands across the bar`() {
        let bar = RateBar(part: 1, goal: nil, thickness: 4, grid: Self.grid)
        let drawing = Drawing(of: bar, on: .white)
        #expect((0..<100).allSatisfy { drawing.isPainted($0, Self.middle) })
        #expect((0..<47).allSatisfy { row in !drawing.isPainted(60, row) })
    }

    @Test
    func `the bar of the hours is open around the mark of today`() async throws {
        let test = try TestSession()
        await test.follow()
        let row = try test.figures().month
        let line = try #require(row.line)
        let today = try #require(row.upToToday?.place)
        // The person is ahead, so the bar goes beyond the mark.
        #expect(line.filled > today)
        let bar = HoursBar(line: line, today: today, grid: Self.grid)
        let drawing = Drawing(of: bar, on: .white)
        let mark = Int((today * 100).rounded())
        #expect(drawing.isPainted(mark - 4, Self.middle))
        #expect(!drawing.isPainted(mark - 2, 48) && !drawing.isPainted(mark + 2, 48))
        #expect(drawing.isPainted(from: mark - 1, to: mark + 1))
        #expect((mark - 1...mark + 1).contains { drawing.isPainted($0, 45) })
        #expect(drawing.isPainted(mark + 4, Self.middle))
    }
}
