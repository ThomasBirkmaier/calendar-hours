import CoreGraphics
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("A bar of a widget")
struct LaneViewTests {
    private static let middle = 20

    /// Draws a bar over 100 points.
    private func drawing(
        filled: Double,
        rail: Double,
        target: Double? = nil,
        today: Double? = nil,
    ) -> Drawing {
        let lane = Lane(filled: filled, rail: rail, target: target, today: today)
        let view = LaneView(
            lane: lane,
            look: .hours,
            bar: .black,
            rail: .black,
            grid: PixelGrid(density: 1),
        )
        return Drawing(of: view, on: .white, width: 100, height: 2 * Self.middle)
    }

    @Test
    func `the bar is thick up to the hours and thin up to the target`() {
        let drawing = drawing(filled: 0.5, rail: 0.8)
        #expect(drawing.isPainted(25, Self.middle) && drawing.isPainted(25, Self.middle - 2))
        #expect(!drawing.isPainted(70, Self.middle - 2))
        #expect(drawing.isPainted(in: CGRect(x: 70, y: 18, width: 1, height: 4)))
        #expect(!drawing.isPainted(from: 82, to: 100))
    }

    @Test
    func `the target stands above and below the bar and not on it`() {
        let drawing = drawing(filled: 0, rail: 0, target: 0.6)
        #expect(drawing.isPainted(in: CGRect(x: 58, y: 12, width: 4, height: 4)))
        #expect(drawing.isPainted(in: CGRect(x: 58, y: 24, width: 4, height: 4)))
        #expect(!drawing.isPainted(in: CGRect(x: 58, y: 18, width: 4, height: 4)))
    }

    @Test
    func `the bar is open beside the mark of today`() {
        let row = CGRect(x: 40, y: 20, width: 20, height: 1)
        let closed = drawing(filled: 1, rail: 1).contents(of: row)
        #expect(closed.allSatisfy { $0 < 60 })
        let open = drawing(filled: 1, rail: 1, today: 0.5).contents(of: row)
        // A light point stands on each side of the mark, which itself is painted.
        let first = open.firstIndex { $0 > 200 }
        let last = open.lastIndex { $0 > 200 }
        #expect(first != nil && first != last)
        if let first, let last { #expect(open[first...last].contains { $0 < 200 }) }
    }

    @Test
    func `without hours the mark of today leaves nothing but itself`() {
        let empty = drawing(filled: 0, rail: 0)
        #expect(!empty.isPainted(from: 0, to: 100))
        let today = drawing(filled: 0, rail: 0, today: 0.5)
        #expect(!today.isPainted(from: 0, to: 48) && !today.isPainted(from: 52, to: 100))
        #expect(today.isPainted(from: 48, to: 52))
    }
}
